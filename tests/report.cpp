// Summarize TEST.HC output without relying on guest floating-point formatting.
#include <algorithm>
#include <array>
#include <cstdint>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <sstream>
#include <stdexcept>
#include <string>
#include <vector>

struct Samples {
  std::vector<double> latency,rate;
};

void require(bool ok)
{
  if (!ok) throw std::runtime_error("Incomplete or invalid benchmark report");
}

double median(std::vector<double> series)
{
  require(series.size()==4);
  std::sort(series.begin()+1,series.end());
  return series[2];
}

// Use the TSC slope across the benchmark if it also agrees with the
// two surrounding intervals. Leave older reports on their printed rate.
static int64_t clockRate(const char *path)
{
  std::ifstream input(path);
  std::string line;
  std::array<double,3> rates{};
  std::array<std::string,3> expected{"Before","During","After"};
  size_t i=0;
  require(bool(std::getline(input,line)) && line.starts_with("Clock check "));
  while (std::getline(input,line)) {
    if (!line.starts_with("Before ") && !line.starts_with("During ") &&
        !line.starts_with("After ")) continue;
    std::istringstream row(line);
    std::string label,unit,in,seconds,extra;
    int64_t ticks;
    double dt;
    require(i<3 && (row>>label>>ticks>>unit>>in>>dt>>seconds) && !(row>>extra) &&
            label==expected[i] && ticks>0 && unit=="ticks" && in=="in" &&
            dt>=(i==1?0.1:0.5) && seconds=="seconds");
    rates[i++]=ticks/dt;
  }
  require(input.eof() && i==3);
  const auto [low,high]=std::minmax_element(rates.begin(),rates.end());
  if (*low<=0 || *high>1.02*(*low) || *high>1e12)
    throw std::runtime_error("Unstable TSC against guest timer");
  return static_cast<int64_t>(rates[1]+0.5);
}

void report(const char *path,bool timed)
{
  std::ifstream input(path);
  std::string line;
  int64_t hz=0;
  const auto calibrated=timed?clockRate(path):0;
  int rows=0,traces=0,cores=0;
  std::array<Samples,2> samples;
  std::string signature,initial;
  bool detailed=false;
  auto finish=[&] {
    require(rows==8 && traces==(detailed ? 4 : 0));
    std::cout<<path<<" on "<<cores<<" CPUs at "<<hz<<" Hz\n"<<std::fixed<<std::setprecision(3);
    for (int i=0;i<2;i++)
      std::cout<<(i ? 1920 : 0)<<" prefill, "<<median(samples[i].latency)
               <<" ms to first sample, "<<median(samples[i].rate)<<" tokens/s\n";
    if (traces) {
      if (initial.empty()) initial=signature;
      std::cout<<signature<<(initial==signature ? "" : " (differs from first worker count)")<<'\n';
    }
    detailed=false;
    signature.clear();
    samples={};
    rows=traces=0;
  };
  while (std::getline(input,line)) {
    auto pos=line.find(" CPUs, TSC ");
    if (pos!=std::string::npos) {
      if (hz) {
        require(!timed);
        finish();
      }
      auto space=line.rfind(' ',pos-1);
      require(space!=line.npos);
      cores=std::stoi(line.substr(space+1,pos-space-1));
      require(cores>=1);
      std::istringstream freq(line.substr(pos+11));
      std::string unit;
      require((freq>>hz>>unit) && hz>0 && unit=="Hz");
      if (timed) {
        std::cout<<"Printed frequency "<<hz<<" Hz, using measured "<<calibrated<<" Hz\n";
        hz=calibrated;
      }
    } else if (line.starts_with("Token traces ")) {
      std::istringstream words(line.substr(13));
      std::uint64_t a=0,b=0;
      require(rows==2*(traces+1) && (words>>std::hex>>a>>b) && a && b);
      if (signature.empty()) signature=line;
      require(signature==line);
      ++traces;
    } else if (line.starts_with("Setup ")) {
      require(hz && !detailed && !rows);
      detailed=true;
      std::cout<<line<<'\n';
    } else if (line.starts_with("prefill ")) {
      int length=0,count=0;
      int64_t first=0,ticks=0;
      std::string prefill,label,unit,tokens,end;
      char comma=0;
      std::istringstream row(line);
      require((row>>prefill>>length>>comma>>label>>first>>unit>>count>>tokens>>ticks>>end)
              && hz>0 && rows<8 && length==(rows%2 ? 1920 : 0) && comma==','
              && label=="first" && first>0 && unit=="ticks," && count==50
              && tokens=="tokens" && ticks>0 && end=="ticks");
      if (timed && first<1000) {
        // A full prompt took only two ticks in one VMware warmup.
        // Keep the warning visible and reject a suspect scored pass.
        if (rows>=2) throw std::runtime_error("Implausible first-sample counter");
        std::cerr<<path<<": discarded warmup measured only "<<first<<" ticks\n";
      }
      auto &s=samples[rows++%2];
      s.latency.push_back(1000.0*first/hz);
      s.rate.push_back(50.0*hz/ticks);
    }
  }
  require(input.eof() && (!timed || (detailed && cores==4)));
  finish();
}

int main(int argc,char **argv)
try {
  const bool timed=argc>1 && std::string(argv[1])=="--clock";
  const int first=timed?2:1;
  if (argc<=first) throw std::runtime_error("Usage: report [--clock] RESULT.DD [...]");
  for (int i=first;i<argc;i++) report(argv[i],timed);
} catch (const std::exception &e) {
  std::cerr<<e.what()<<'\n';
  return 1;
}
