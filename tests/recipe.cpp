// The COM1 monitor prints overlapping terminal tails. Count each native
// step once, and reject conflicting lines from a second run.
#include <cmath>
#include <fstream>
#include <iostream>
#include <map>
#include <sstream>
#include <stdexcept>
#include <string>

struct Stage {
  int steps,batch,context;
  std::string setup,output;
};

static const std::map<std::string,Stage> recipe{
  {"pretrain",{215,60,128,"15 cores | batch=60 | seq=128","elijah.bin"}},
  {"yarn",{20,18,2048,"6 cores | batch=18 | seq=2048","elijah_yarn.bin"}},
  {"sft",{150,30,0,"15 cores | batch=30 | samples=337","elijah_sft_2048.bin"}}
};

struct Entry {
  double loss,lr,rate,seconds;
  bool operator==(const Entry &) const =default;
};

static void check(bool ok,const std::string &msg)
{
  if (!ok) throw std::runtime_error(msg);
}

static void targets(const char *path,const std::map<int,Entry> &rows)
{
  std::ifstream in(path,std::ios::binary);
  std::string line;
  check(bool(std::getline(in,line)) && line=="Encoded 337 pairs, longest 108 tokens.",
        "Missing original SFT replay");
  int previous=0;
  for (const auto &[step,e]:rows) {
    check(bool(std::getline(in,line)),"Short target replay");
    auto prefix="After step "+std::to_string(step)+", "+std::to_string(30*(step+1))+" draws, ";
    check(line.starts_with(prefix),"Unexpected step or draw count");
    const int n=std::stoi(line.substr(prefix.size()));
    check(n>previous && line==prefix+std::to_string(n)+" targets.","Invalid target count");
    // The trainer prints whole tokens/s and tenths of a second.
    check((e.seconds-0.05)*(e.rate-0.5)<=n && n<=(e.seconds+0.05)*(e.rate+0.5),
          "Rate or duration disagrees with replay at step "+std::to_string(step));
    previous=n;
  }
  check(previous==345532 && std::getline(in,line) &&
        line=="Native replay matches the independent count.","Unexpected final target count");
  std::cout<<"All "<<rows.size()<<" logged SFT rates agree with the replay ("
           <<previous<<" targets)\n";
}

int main(int argc,char **argv)
try {
  check((argc==3 || (argc==4 && std::string(argv[1])=="sft")) && recipe.contains(argv[1]),
        "Usage: recipe pretrain|yarn|sft serial.log [SFT-TARGETS.DD]");
  const auto &stage=recipe.at(argv[1]);
  std::ifstream in(argv[2],std::ios::binary);
  check(bool(in),"Cannot read guest log");
  std::map<int,Entry> rows;
  bool setup=false,saved=false;
  std::string line;
  while (std::getline(in,line)) {
    if (line.find(stage.setup)!=line.npos) setup=true;
    if (line.find("saved "+stage.output+" (")!=line.npos) saved=true;
    const auto pos=line.find("step ");
    if (pos==line.npos) continue;
    std::istringstream r(line.substr(pos+5));
    int step=0,steps=0;
    char sep=0,one=0,two=0,three=0,four=0,unit=0;
    std::string loss,lr,rate;
    Entry e{};
    if (!(r>>step>>sep>>steps>>one>>loss>>e.loss>>two>>lr>>e.lr
           >>three>>e.rate>>rate>>four>>e.seconds>>unit)) continue;
    check(sep=='/' && steps==stage.steps && step>=0 && step<steps &&
          (!(step%5) || step==steps-1) && one=='|' && two=='|' && three=='|' &&
          four=='|' && loss=="loss" && lr=="lr" && rate=="tok/s" && unit=='s',
          "Unexpected progress line");
    check(std::isfinite(e.loss) && e.loss>=0 && e.lr>=0 && std::isfinite(e.lr) &&
          std::isfinite(e.rate) && e.rate>0 && e.seconds>0 && std::isfinite(e.seconds),
          "Invalid measurement");
    const auto [it,inserted]=rows.emplace(step,e);
    check(inserted || it->second==e,"Conflicting values for step "+std::to_string(step));
  }
  check(in.eof() && setup,"Missing stage configuration");
  double previous=0;
  for (int i=0;i<stage.steps;i++) {
    if (i%5 && i!=stage.steps-1) continue;
    check(rows.contains(i),"Missing step "+std::to_string(i));
    const auto &e=rows.at(i);
    check(e.seconds>previous,"Guest clock went backwards");
    previous=e.seconds;
  }
  check(saved,"Missing final save of "+stage.output);
  if (argc==4) targets(argv[3],rows);
  const auto &last=rows.rbegin()->second;
  std::cout<<argv[1]<<", "<<rows.size()<<" distinct progress rows, "
           <<stage.steps<<" updates, ";
  if (stage.context) std::cout<<stage.steps*stage.batch*stage.context<<" targets";
  else std::cout<<stage.steps*stage.batch<<" sampled pairs";
  std::cout<<", loss "<<rows.at(0).loss<<" to "<<last.loss
           <<", "<<last.seconds<<" guest seconds through last update, "
           <<last.rate<<" tokens/s\n";
} catch (const std::exception &e) {
  std::cerr<<e.what()<<'\n';
  return 1;
}
