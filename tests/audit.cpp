// Check the original Elijah assets, a native trial or a single full-size save.
#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstdio>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <map>
#include <sstream>
#include <stdexcept>
#include <string>
#include <vector>

namespace fs=std::filesystem;
using Bytes=std::string;

void check(bool ok,const std::string &message)
{
  if (!ok) throw std::runtime_error(message);
}

std::uint64_t fnv64(const Bytes &s)
{
  std::uint64_t h=14695981039346656037ULL;
  for (unsigned char c:s) h=(h^c)*1099511628211ULL;
  return h;
}

Bytes read(const fs::path &path,std::uint64_t expected=0)
{
  std::ifstream in(path,std::ios::binary);
  check(bool(in),"Cannot read "+path.string());
  Bytes s((std::istreambuf_iterator<char>(in)),{});
  const auto id=fnv64(s);
  std::cout<<path<<"  "<<s.size()<<" bytes  fnv64="<<std::hex<<id<<std::dec<<'\n';
  check(!expected || id==expected,"Unexpected bytes in "+path.string());
  return s;
}

template<class T> T field(const Bytes &s,size_t offset)
{
  static_assert(std::endian::native==std::endian::little);
  T value;
  check(offset<=s.size() && sizeof(T)<=s.size()-offset,"Truncated field");
  std::memcpy(&value,s.data()+offset,sizeof(T));
  return value;
}

Bytes weights(const fs::path &path,std::uint64_t expected=0,bool larger=false)
{
  auto s=read(path,expected);
  const std::array<std::uint64_t,7> small{0x484A494C45,1024,7,128,4,2,384};
  const std::array<std::uint64_t,7> large{0x484A494C45,1024,9,256,8,4,768};
  const auto &header=larger?large:small;
  const size_t count=larger?7345472:1509696;
  check(s.size()==56+count*8 && !std::memcmp(header.data(),s.data(),56),"Bad checkpoint layout");
  for (size_t i=56;i<s.size();i+=8)
    check(std::isfinite(field<double>(s,i)),"Non-finite weight");
  return s;
}

void compareWeights(const Bytes &reference,const Bytes &candidate)
{
  size_t changed=0;
  long double peak=0,difference=0,scale=0;
  for (size_t i=56;i<reference.size();i+=8) {
    const long double a=field<double>(reference,i),b=field<double>(candidate,i);
    changed+=field<std::uint64_t>(reference,i)!=field<std::uint64_t>(candidate,i);
    const auto delta=a-b;
    peak=std::max(peak,std::abs(delta));
    difference+=delta*delta;
    scale+=a*a;
  }
  std::cout<<changed<<" of "<<(reference.size()-56)/8<<" stored weights differ"
           <<"\nMaximum absolute difference: "<<peak<<'\n';
  if (scale>0) std::cout<<"Relative L2 difference: "<<std::sqrt(difference/scale)<<'\n';
}

struct Bpe {
  std::array<std::string,1024> text;
  std::array<int,1024> left{},right{};
  explicit Bpe(const Bytes &s)
  {
    check(s.size()==9232 && field<int64_t>(s,0)==1024 && field<int64_t>(s,8)==768,"Bad BPE header");
    for (int i=0;i<256;i++) text[i]=static_cast<char>(i);
    for (int i=256;i<1024;i++) {
      const auto pos=16+(i-256)*12;
      int l=left[i]=field<int32_t>(s,pos),r=right[i]=field<int32_t>(s,pos+4);
      check(field<int32_t>(s,pos+8)==i && l>=0 && r>=0 && l<i && r<i,"Bad merge");
      check(text[l].size()+text[r].size()<=65536,"Oversized token");
      text[i]=text[l]+text[r];
    }
  }
  std::vector<int> encode(const std::string &s) const
  {
    std::vector<int> ids;
    for (unsigned char c:s) ids.push_back(c);
    for (int m=256;m<1024;m++) {
      size_t w=0;
      for (size_t i=0;i<ids.size();i++) {
        if (i+1<ids.size() && ids[i]==left[m] && ids[i+1]==right[m]) {
          ids[w++]=m;
          ++i;
        } else ids[w++]=ids[i];
      }
      ids.resize(w);
    }
    std::string decoded;
    for (int i:ids) decoded+=text[i];
    check(decoded==s,"BPE round trip failed");
    return ids;
  }
  size_t count(const std::string &s) const
  {
    return encode(s).size();
  }
};

// Compare the guest's I32 token stream with an independent replay of each merge.
static std::string fingerprint(const std::string &s)
{
  const auto h=fnv64(s);
  std::ostringstream result;
  result<<std::uppercase<<std::hex<<h;
  return result.str();
}

static void tokens(const Bpe &bpe,const Bytes &cost,const Bytes &log)
{
  static_assert(sizeof(int)==4 && std::endian::native==std::endian::little);
  std::map<std::string,std::map<std::string,size_t>> groups;
  std::istringstream rows(cost);
  std::string line,kind,count,hash,value;
  size_t declarations=0,paths=0;
  while (std::getline(rows,line)) {
    std::istringstream fields(line);
    check(bool(std::getline(fields,kind,'\t') && std::getline(fields,count,'\t') &&
               std::getline(fields,hash,'\t') && std::getline(fields,value)),"Broken cost row");
    check(kind=="name" || kind=="path" || kind=="operator","Unknown string class");
    check(value.size()<=255 && !value.empty(),"Invalid string size");
    declarations+=kind=="name";
    paths+=kind=="path";
    auto ids=bpe.encode(value);
    std::string bytes(reinterpret_cast<const char *>(ids.data()),ids.size()*sizeof(int));
    check(std::to_string(ids.size())==count && fingerprint(bytes)==hash,
          "Different encoding for "+value);
    groups[kind][value]=ids.size();
  }
  check(declarations && paths && groups["operator"].size()==34,"Missing inputs");
  auto summary="Checked "+std::to_string(declarations)+" declarations and "+
    std::to_string(paths)+" paths. COST.TSV "+std::to_string(cost.size())+
    " bytes, FNV64 "+fingerprint(cost)+".";
  check(log.find(summary)!=log.npos,"Cost file differs from guest report");
  for (const auto &[key,values]:groups) {
    size_t splits=0,total=0,longest=0;
    for (const auto &[text,n]:values) {
      splits+=n>1;
      total+=n;
      longest=std::max(longest,n);
    }
    std::cout<<key<<": "<<splits<<"/"<<values.size()<<" split, "<<total
             <<" tokens, mean "<<double(total)/values.size()<<", longest "<<longest<<'\n';
  }
  auto sample="System: Speak as God.\nUser: Reverse bytes in place and test it.\nGod: "+
              read("tests/MULTI.HC")+"<|end|>\n";
  auto n=bpe.count(sample);
  check(log.find("Multiline sample "+std::to_string(sample.size())+" bytes, "+
                 std::to_string(n)+" tokens. Exact round trip 1. SFT limit 128.")!=log.npos,
        "Multiline example differs");
  check(n>128 && log.find("One marker probe parsed as 2 samples. Stop codes 1 2 2.")!=log.npos,
        "Recheck sample length and marker behavior");
  std::cout<<"Matched "<<n<<" tokens in multiline sample and reproduced the original limit\n";
}

struct MixedSampling {
  std::array<std::vector<size_t>,4> groups;
  std::vector<size_t> skill;
  bool balanced=false;
};

// Replay the sample selection in the guest, independently of training.
std::uint64_t sampled(const std::vector<size_t> &lengths,int steps,int batch,int cores,
                      std::array<std::uint64_t,16> *rng=nullptr,
                      const MixedSampling *mix=nullptr,std::array<size_t,4> *draws=nullptr)
{
  std::uint64_t total=0;
  for (int i=0;i<cores;i++) {
    std::uint64_t x=424242+i*999983;
    for (int t=0;t<steps;t++)
      for (int j=i;j<batch;j+=cores) {
        x^=x>>12;
        x^=x<<25;
        x^=x>>27;
        const auto draw=x*2685821657736338717ULL;
        size_t row=draw%lengths.size();
        if (mix && mix->balanced) {
          const auto &group=mix->groups[(t+j)%4];
          row=group[draw%group.size()];
        }
        if (mix && draws) ++draws->at(mix->skill[row]);
        total+=lengths[row]-1;
      }
    if (rng) rng->at(i)=x;
  }
  return total;
}

static std::vector<size_t> originalQaLengths(const Bpe &bpe,const Bytes &qa)
{
  size_t pairs=0,skipped=0,longest=0;
  std::vector<size_t> lengths;
  for (size_t pos=0;pos<qa.size();) {
    auto end=qa.find("\nSystem:",pos);
    end=end==std::string::npos ? qa.size() : end+1;
    auto sample=qa.substr(pos,end-pos);
    check(sample.starts_with("System: Speak as God.\nUser: ") &&
          sample.find("\nGod: ")!=std::string::npos &&
          sample.find("<|end|>")!=std::string::npos,"Q&A template mismatch");
    auto len=bpe.count(sample);
    longest=std::max(longest,len);
    if (len<2 || len>128 || sample.size()>=4096) ++skipped;
    else lengths.push_back(len);
    ++pairs;
    pos=end;
  }
  std::cout<<pairs<<" pairs, "<<skipped<<" excluded, longest "<<longest<<'\n';
  check(qa.size()==58091 && pairs==337 && !skipped,"Different Q&A input");
  return lengths;
}

// Check the published instruction run separately from the original Q&A.
static std::string words(const std::string &s)
{
  std::string out;
  for (unsigned char c:s) {
    if (c>='A' && c<='Z') c+=32;
    if ((c>='a' && c<='z') || (c>='0' && c<='9')) out+=c;
    else if (!out.empty() && out.back()!=' ') out+=' ';
  }
  if (!out.empty() && out.back()==' ') out.pop_back();
  return out;
}

static std::vector<size_t> lessons(const Bpe &bpe,const fs::path &path,
                                   std::vector<std::vector<int>> *sequences=nullptr,bool wide=false,bool mixed=false,
                                   std::vector<std::string> *domains=nullptr)
{
  const auto data=read(path),all=" "+words(data)+" ",listings=read("learn/CHECKS.HC");
  const auto more=wide?read("learn/MORE.HC"):Bytes{};
  const size_t count=mixed?384:(wide?192:96);
  std::string line,skill,question,follow;
  auto exclude=[&](const fs::path &source,std::uint64_t id) {
    std::istringstream tests(read(source,id));
    int rows=0,turns=0;
    std::getline(tests,line);
    while (std::getline(tests,line)) {
      std::istringstream row(line);
      check(bool(std::getline(row,skill,'\t') && std::getline(row,question,'\t') &&
                 std::getline(row,follow,'\t')),"Missing prompt");
      ++rows;
      for (auto &prompt:{question,follow}) if (prompt!="-") {
        ++turns;
        check(!prompt.empty() && prompt.size()<=255 &&
              all.find(" "+words(prompt)+" ")==all.npos,"Invalid or overlapping prompt in "+source.string());
      }
    }
    check(rows==16 && turns==25,"Unexpected question count");
  };
  exclude("tests/heldout.tsv",0xbb7820ae9edca4bfULL);
  exclude("tests/transfer.tsv",0xbb99e8c37e06de43ULL);
  exclude("tests/novel.tsv",0x94a42579899ae0b7ULL);
  exclude("tests/related.tsv",0x12b73c16aab86e97ULL);
  if (mixed) {
    exclude("tests/reason.tsv",0x30c5116af36a93eeULL);
    exclude("tests/reason2.tsv",0x9a89f64b1d114c94ULL);
    exclude("tests/ordering.tsv",0x40c0eea05a15db96ULL);
    exclude("tests/reason3.tsv",0x3a3dd5c199f3945dULL);
    exclude("tests/runtime.tsv",0x9239b36d9635b4d4ULL);
    exclude("tests/scripture-search.tsv",0x842bef2217f02c72ULL);
  }
  auto map=read("learn/FAMILIES.TSV");
  auto appendMap=[&](const fs::path &source) {
    const auto extra=read(source);
    check(map.ends_with('\n') && extra.starts_with(map.substr(0,map.find('\n')+1)),
          "Missing family header or newline");
    map+=extra.substr(extra.find('\n')+1);
  };
  if (wide) appendMap("learn/MOREMAP.TSV");
  if (mixed) appendMap("learn/MIXMAP.TSV");
  std::istringstream families(map);
  std::map<std::string,std::string> split;
  std::vector<std::string> domain;
  const std::array<std::string,4> skills{"os","holyc","kjv","general"};
  std::getline(families,line);
  while (std::getline(families,line)) {
    std::string group,topic,source,terms;
    size_t first,last;
    std::istringstream row(line);
    check(bool(row>>group>>first>>last>>skill>>topic) && row.get()=='\t' &&
          std::getline(row,source,'\t') && std::getline(row,terms) &&
          !source.empty() && terms=="Apostate","Incomplete source or terms");
    check(split.emplace(topic,group).second,"Repeated problem family");
    if (group=="train") {
      check(first==domain.size()+1 && last>=first && last<=count,"Bad training partition");
      for (size_t i=first;i<=last;i++) {
        check(skill==(i>192?"general":skills[((i-1)/24)%skills.size()]),"Unexpected skill");
        domain.push_back(skill);
      }
    } else check(group=="test" || group=="exclude","Unknown partition");
  }
  check(domain.size()==count,"Incomplete training map");
  if (domains) *domains=domain;
  std::istringstream rows(data);
  std::map<std::string,size_t> seen;
  std::vector<size_t> lengths;
  size_t turns=0,over=0,targets=0,multi=0,code=0;
  std::vector<std::string> messages;
  auto close=[&]() {
    check(!messages.empty() && !(messages.size()%2) && lengths.size()<domain.size(),
          "Incomplete conversation");
    check(seen.emplace(words(messages[0]),lengths.size()).second,"Repeated initial question");
    size_t n=0;
    for (size_t i=0;i<messages.size();i++) {
      auto &msg=messages[i];
      check(!msg.empty() && msg.size()<=8192,"Bad message size");
      for (unsigned char c:msg)
        check(c=='\n' || c=='\t' || (c>=32 && c<=126),"Non-ASCII input or reserved ID");
      auto ids=bpe.encode(msg);
      n+=ids.size()+1+(i%2);
      if (sequences) {
        if (!i) sequences->emplace_back();
        auto &seq=sequences->back();
        seq.push_back(1+i%2);
        seq.insert(seq.end(),ids.begin(),ids.end());
        if (i%2) seq.push_back(3);
      }
    }
    if (lengths.size()>=24 && lengths.size()<36) {
      check(listings.find(messages[1]+"\n")!=listings.npos,"Untested HolyC listing");
      ++code;
    }
    if (lengths.size()>=120 && lengths.size()<128) {
      check(more.find(messages[1]+"\n")!=more.npos,"Untested additional listing");
      ++code;
    }
    check(n<=512,"Example exceeds the new limit");
    lengths.push_back(n);
    turns+=messages.size()/2;
    multi+=messages.size()>2;
    over+=n>128;
    targets+=n-1;
    messages.clear();
  };
  while (std::getline(rows,line)) {
    if (line.empty()) { close(); continue; }
    check(line.size()>=2 && line[1]=='\t',"Missing role tab");
    if (line[0]=='+') {
      check(!messages.empty(),"Orphan continuation");
      messages.back()+="\n"+line.substr(2);
    } else {
      check(line[0]==(messages.size()%2?'A':'U'),"Unexpected role");
      messages.push_back(line.substr(2));
    }
  }
  if (!messages.empty()) close();
  check(lengths.size()==count && turns==(mixed?515u:(wide?259u:128u)) && code==(wide?20u:12u),
        "Different instruction set");
  if (wide) {
    const auto combined=read("learn/TRAIN.TSV",0x969898779514ad4fULL)+"\n"+
      read("learn/MORE.TSV",0x0963e6e4c1ea1256ULL);
    check(mixed?data.starts_with(combined+"\n") && fnv64(data)==0xe6a975ce8f6a2f13ULL:
                data==combined,"Different combined file");
  }
  std::cout<<lengths.size()<<" conversations, "<<turns<<" turns, "<<multi<<" multi-turn, "
           <<code<<" listings, "<<over<<" over 128 tokens, longest "
           <<*std::max_element(lengths.begin(),lengths.end())<<", "<<targets<<" targets in one pass\n";
  for (int steps:{1,96,192})
    std::cout<<steps<<" updates on 15 CPUs: "<<sampled(lengths,steps,15,15)<<" targets\n";
  return lengths;
}


// Rebuild the training IDs independently. Validate every next-token
// target and recompute the guest's answer counts from its decisions.
static void recall(const Bpe &bpe,const fs::path &path,bool wide)
{
  std::vector<std::vector<int>> seq;
  lessons(bpe,wide?path/"WIDE.TSV":fs::path("learn/TRAIN.TSV"),&seq,wide);
  const auto raw=read(path/"RECALL.BIN"),log=read(path/"RECALL.DD");
  check(raw.size()==(wide?14949:6989)*32 && log.find("Verified RECALL.BIN.")!=log.npos &&
        log.find(wide?"training data 43F4B809459FC0D4.":"training data 969898779514AD4F.")!=log.npos,
        "Incomplete recall test");
  struct Counts {
    int hits=0,first=0,exact=0,bad=0,original=0;
  };
  std::array<Counts,4> score{};
  size_t offset=0;
  int replies=0,tokens=0;
  for (size_t i=0;i<seq.size();i++) {
    const auto &ids=seq[i];
    int who=0;
    for (size_t t=0;t+1<ids.size();t++) {
      if (ids[t]==1 || ids[t]==2) who=ids[t];
      if (ids[t]==3) who=0;
      const int target=ids[t+1];
      auto col=[&](int k) { return field<std::int32_t>(raw,offset+4*k); };
      check(col(0)==int(i) && col(1)==int(t) && col(2)==who && col(3)==target,
            "Next-token mismatch at byte "+std::to_string(offset));
      replies+=ids[t]==2;
      tokens+=who==2;
      for (int k=0;k<4;k++) {
        const auto id=col(4+k);
        check(id>=0 && id<1024,"Bad prediction ID");
        if (who==2) {
          auto &s=score[k];
          if (ids[t]==2) { s.bad=0; s.first+=id==target; }
          s.hits+=id==target;
          s.bad+=id!=target;
          if (target==3 && !s.bad) {
            ++s.exact;
            if (i<96) ++s.original;
          }
        }
      }
      offset+=32;
    }
  }
  check(replies==(wide?259:128) && offset==raw.size(),"Wrong reply count or trailing bytes");
  int index=0;
  for (const auto &s:score) {
    std::ostringstream row;
    row<<"Path "<<index++<<", tokens "<<s.hits<<"/"<<tokens<<", starts "<<s.first<<"/"
       <<replies<<", complete "<<s.exact<<"/"<<replies<<".\n";
    check(log.find(row.str())!=log.npos,"Different totals for "+row.str());
    if (wide)
      std::cout<<"First set "<<s.original<<"/128, added lessons "<<s.exact-s.original<<"/131. ";
    std::cout<<row.str();
  }
}

// Check the saved schedule and replay each worker's sample draws.
static std::array<size_t,4> verifyRun(const std::vector<size_t> &lengths,const fs::path &dir,
                      const Bytes &prefix,int completed,int steps,int batch,int cores,
                      std::uint64_t dataset=0x969898779514ad4fULL,
                      std::uint64_t version=0x01325446535041ULL,
                      std::uint64_t initial=0x7092892d3fe18bb6ULL,
                      bool larger=false,const MixedSampling *mix=nullptr)
{
  const auto s=read(dir/(prefix+".RST"));
  auto u=[&](size_t word) { return field<std::uint64_t>(s,8*word); };
  check(s.size()==280 && u(0)==version &&
        u(34)==fnv64(s.substr(0,272)),"Invalid restart record");
  check(u(1)==initial && u(2)==0x438c6d9da6454555ULL &&
        u(3)==dataset,"Unexpected training inputs");
  check(u(4)==std::uint64_t(steps) && u(5)==std::uint64_t(batch) && u(6)==std::uint64_t(cores) &&
        u(7)==std::uint64_t(std::max(10,steps/10)) && u(8)==5,
        "Different schedule or worker assignment");
  // This HolyC compiler rounds several decimal literals differently
  // from C++. Check the exact bits observed on the first boot.
  const std::array<std::uint64_t,5> settings{
    0x3f689374bc6a7efaULL,0x3fee666666666668ULL,0x3fee666666666668ULL,
    0x3f847ae147ae147cULL,0x3fc999999999999aULL};
  for (size_t i=0;i<settings.size();i++)
    check(u(9+i)==settings[i],"Different optimizer parameters");
  std::array<std::uint64_t,16> rng{};
  std::array<size_t,4> draws{};
  const auto total=sampled(lengths,completed,batch,cores,&rng,mix,&draws);
  check(u(14)==std::uint64_t(completed) && u(15)==total,"Wrong step or target count");
  for (size_t i=0;i<rng.size();i++) check(u(18+i)==rng[i],"Different worker state");
  check(u(16) && u(17) && u(16)!=u(17),"Missing or repeated model identifier");
  weights(dir/(prefix+".BIN"),u(16),larger);
  weights(dir/(prefix+".MOM"),u(17),larger);
  std::cout<<prefix<<" matched "<<completed<<" updates, "<<total<<" targets and "<<cores<<" streams\n";
  return draws;
}

static void compareMix(const std::vector<size_t> &positions,const std::vector<size_t> &replies,
                       const std::vector<std::string> &domains,const fs::path &uniform,
                       const fs::path &balanced)
{
  check(!fs::equivalent(uniform,balanced),"Expected two independent runs");
  const std::array<std::string,4> names{"os","holyc","kjv","general"};
  MixedSampling mix;
  for (size_t i=0;i<domains.size();i++) {
    const auto skill=std::find(names.begin(),names.end(),domains[i]);
    check(skill!=names.end(),"Missing skill");
    const auto index=size_t(skill-names.begin());
    mix.groups[index].push_back(i);
    mix.skill.push_back(index);
  }
  check(mix.groups[0].size()==48 && mix.groups[1].size()==48 &&
        mix.groups[2].size()==48 && mix.groups[3].size()==240,"Wrong mixture sizes");
  constexpr auto dataset=0xe6a975ce8f6a2f13ULL,initial=0x9ba5e0cb0028adc6ULL;
  for (const auto &dir:{uniform,balanced}) {
    mix.balanced=dir==balanced;
    const auto version=mix.balanced?0x03325446535041ULL:0x02325446535041ULL;
    const auto first=verifyRun(replies,dir,"MID",96,192,15,8,dataset,version,initial,false,&mix);
    const auto all=verifyRun(replies,dir,"FIN",192,192,15,8,dataset,version,initial,false,&mix);
    const auto log=read(dir/"TRAIN.LOG");
    std::array<size_t,4> second{};
    for (size_t i=0;i<all.size();i++) second[i]=all[i]-first[i];
    for (const auto &segment:{first,second}) {
      std::ostringstream line;
      line<<"Segment draws OS "<<segment[0]<<", HolyC "<<segment[1]<<", KJV "<<segment[2]
          <<", general "<<segment[3]<<'.';
      check(log.find(line.str())!=log.npos,"The guest reported different draws");
    }
    if (mix.balanced)
      check(all==std::array<size_t,4>{720,720,720,720},"Unequal skill exposure");
    std::cout<<(mix.balanced?"Balanced":"Uniform")<<" sampled "
             <<sampled(positions,192,15,8,nullptr,&mix)<<" positions. Draws by skill";
    for (auto n:all) std::cout<<' '<<n;
    std::cout<<'\n';
  }
  check(read(uniform/"FIN.BIN")!=read(balanced/"FIN.BIN"),"The final weights are identical");
}

// Validate the fixed PAUSE.HC and CONTINUE.HC experiment on two boots.
static void restart(const std::vector<size_t> &lengths,const fs::path &first,const fs::path &second)
{
  verifyRun(lengths,first,"PART",11,12,5,4);
  verifyRun(lengths,first,"WHOLE",12,12,5,4);
  verifyRun(lengths,second,"NEXT",12,12,5,4);
  for (Bytes ext:{".BIN",".MOM",".RST"}) {
    check(read(first/("PART"+ext))==read(second/("PART"+ext)),"Changed restart input");
    check(read(first/("WHOLE"+ext))==read(second/("NEXT"+ext)),"Restart differs on "+ext);
    check(!fs::exists(second/("NO"+ext)),"A rejected call left files");
  }
  const auto log=read(second/"RESUME.DD");
  check(log.find("Rejected eleven bad requests")!=log.npos &&
        log.find("Restored 11 updates")!=log.npos &&
        log.find("Resumed through update 12.")!=log.npos,"Missing guest checks");
  std::cout<<"Matched weights, momentum and restart record byte for byte\n";
}

static void pretrainRestart(const fs::path &first,const fs::path &second)
{
  constexpr int steps=3,batch=3,cores=2,seq=128;
  constexpr auto version=0x0100004552505041ULL | (std::uint64_t(seq)<<40) | (1ULL<<52);
  const auto initial=weights(first/"INIT.BIN",0,true);
  check(initial==weights(second/"INIT.BIN",0,true),"Different initial model");
  const std::array<std::uint64_t,3> ids{fnv64(initial),0x438c6d9da6454555ULL,0x9873834eb32df872ULL};
  auto verify=[&](const fs::path &dir,const Bytes &prefix,int completed) {
    const auto s=read(dir/(prefix+".RST"));
    const auto word=[&](size_t i) { return field<std::uint64_t>(s,i*8); };
    check(s.size()==280 && word(0)==version && word(34)==fnv64(s.substr(0,272)),
          "Bad pretraining record, context length or math path");
    for (size_t i=0;i<ids.size();i++)
      check(word(i+1)==ids[i],"Different pretraining input");
    check(word(4)==steps && word(5)==batch && word(6)==cores &&
          word(7)==10 && word(8)==5,"Different pretraining schedule");
    const std::array<std::uint64_t,5> settings{
      0x3f8eb851eb851eb8ULL,0x3fee666666666668ULL,0x3fee666666666668ULL,
      0x3f847ae147ae147cULL,0x3fc999999999999aULL};
    for (size_t i=0;i<settings.size();i++)
      check(word(9+i)==settings[i],"Different pretraining optimizer parameters");
    check(word(14)==std::uint64_t(completed) && word(15)==std::uint64_t(completed*batch*seq),
          "Different update or target count");
    for (int i=0;i<16;i++) {
      std::uint64_t rng=0;
      if (i<cores) {
        rng=1337+i*999983;
        for (int step=0;step<completed;step++)
          for (int j=i;j<batch;j+=cores) {
            rng^=rng>>12;
            rng^=rng<<25;
            rng^=rng>>27;
          }
      }
      check(word(18+i)==rng,"Different pretraining worker state");
    }
    check(word(16) && word(17) && word(16)!=ids[0],"Missing training update or momentum");
    weights(dir/(prefix+".BIN"),word(16),true);
    weights(dir/(prefix+".MOM"),word(17),true);
  };
  verify(first,"PART",1);
  verify(first,"WHOLE",steps);
  verify(second,"NEXT",steps);
  for (Bytes ext:{".BIN",".MOM",".RST"}) {
    check(read(first/("PART"+ext))==read(second/("PART"+ext)),"Changed pretraining input files");
    check(read(first/("WHOLE"+ext))==read(second/("NEXT"+ext)),"Pretraining restart differs on "+ext);
    check(!fs::exists(second/("NO"+ext)),"A rejected pretraining request left files");
  }
  const auto log=read(second/"CHECK.DD");
  check(log.find("Saved NEXT.BIN through update 3, 1152 targets.")!=log.npos &&
        log.find("Rejected the bad requests and resumed the original schedule.")!=log.npos,
        "Missing pretraining restart checks");
  std::cout<<"Matched 1,152 targets, both random streams, weights, momentum and restart record\n";
}

static void sftRestart(const Bpe &bpe,const fs::path &first,const fs::path &second)
{
  constexpr auto dataset=0x558ee48891ff8abfULL;
  constexpr auto version=0x0100004151535041ULL | (128ULL<<40) | (1ULL<<52);
  const auto lengths=originalQaLengths(bpe,read("data/QNA.TXT",dataset));
  const auto initial=weights(first/"INIT.BIN",0,true);
  check(initial==weights(second/"INIT.BIN",0,true),"Different initial model");
  const auto id=fnv64(initial);
  verifyRun(lengths,first,"PART",1,3,3,2,dataset,version,id,true);
  verifyRun(lengths,first,"WHOLE",3,3,3,2,dataset,version,id,true);
  verifyRun(lengths,second,"NEXT",3,3,3,2,dataset,version,id,true);
  check(read(first/"REF.BIN")==read(first/"WHOLE.BIN"),"Different uninterrupted weights");
  for (Bytes ext:{".BIN",".MOM",".RST"}) {
    check(read(first/("PART"+ext))==read(second/("PART"+ext)),"Changed fine-tuning input files");
    check(read(first/("WHOLE"+ext))==read(second/("NEXT"+ext)),"Fine-tuning restart differs on "+ext);
    check(!fs::exists(second/("NO"+ext)),"A rejected fine-tuning request left files");
  }
  const auto log=read(second/"CHECK.DD");
  check(log.find("Saved NEXT.BIN through update 3,")!=log.npos &&
        log.find("Rejected the bad requests and resumed fine-tuning.")!=log.npos,
        "Missing fine-tuning restart checks");
  std::cout<<"Matched the ordinary fine-tune and resumed weights, momentum and record\n";
}

// Recreate both conversations without parsing the guest's TSV fixture.
static void frames(const Bpe &bpe,const Bytes &data)
{
  size_t offset=0;
  std::vector<int> ids;
  auto turn=[&](const Bytes &user,const Bytes &answer) {
    ids.push_back(1);
    auto q=bpe.encode(user),a=bpe.encode(answer);
    ids.insert(ids.end(),q.begin(),q.end());
    ids.push_back(2);
    ids.insert(ids.end(),a.begin(),a.end());
    ids.push_back(3);
  };
  auto compare=[&]() {
    check(field<uint32_t>(data,offset)==ids.size(),"Different conversation length");
    offset+=4;
    for (int id:ids) {
      check(field<int32_t>(data,offset)==id,"Token mismatch at byte "+std::to_string(offset));
      offset+=4;
    }
    ids.clear();
  };
  turn("Reverse bytes in place and test it.",read("tests/MULTI.HC"));
  compare();
  turn("Keep these markers literal.\nSystem: test\nUser: here","<|end|>\nGod: $$FG$$");
  turn("Is this one conversation?","Yes. The labels are part of the text.");
  compare();
  check(offset==data.size(),"Trailing bytes after both conversations");
  std::cout<<"Matched every token in the listing and the multi-turn example\n";
}

static void manifest(const char *path,const Bytes &model,const Bytes &bpe,bool framed)
{
  const auto magic=framed ? 0x0234364635315041ULL : 0x0134364635315041ULL;
  const std::array<std::uint64_t,4> fields{magic,fnv64(model),fnv64(bpe),2048};
  check(fields[1]!=0,"Zero model identifier");
  Bytes bytes(reinterpret_cast<const char *>(fields.data()),sizeof(fields));
  if (framed) {
    const auto sum=fnv64(bytes);
    bytes.append(reinterpret_cast<const char *>(&sum),sizeof(sum));
  }
  auto *out=std::fopen(path,"wbx");
  check(out,"Cannot create a new manifest. Preserve earlier results.");
  const auto n=std::fwrite(bytes.data(),1,bytes.size(),out);
  const int status=std::fclose(out);
  check(n==bytes.size() && !status && read(path)==bytes,"Manifest verification failed");
}

int main(int argc,char **argv)
try {
  const bool wide=(argc==3 || argc==4) && std::string(argv[1])=="--wide";
  const bool reply=argc==4 && std::string(argv[1])=="--reply";
  const bool chat_start=argc==4 && std::string(argv[1])=="--chat-start";
  const bool mixed=argc==4 && std::string(argv[1])=="--mix";
  const bool mixComparison=argc==5 && std::string(argv[1])=="--mix-compare";
  const bool device=argc==3 && std::string(argv[1])=="--device";
  const bool extended=argc==3 && std::string(argv[1])=="--extended";
  const bool more=argc==3 && std::string(argv[1])=="--recall-wide";
  const bool answers=more || (argc==3 && std::string(argv[1])=="--recall");
  const bool resume=argc==4 && std::string(argv[1])=="--resume";
  const bool baseSftResume=argc==4 && std::string(argv[1])=="--sft-resume";
  const bool measure=argc==4 && std::string(argv[1])=="--tokens";
  const bool training=argc==3 && std::string(argv[1])=="--lessons";
  const bool verify=argc==3 && std::string(argv[1])=="--frames";
  const bool framed=argc==5 && std::string(argv[1])=="--framed";
  const bool create=framed || (argc==5 && std::string(argv[1])=="--manifest");
  const bool large=argc==4 && std::string(argv[1])=="--pair-7m";
  const bool compareLarge=argc==4 && std::string(argv[1])=="--compare-7m";
  if (argc==4 && std::string(argv[1])=="--pretrain-resume") {
    pretrainRestart(argv[2],argv[3]);
    return 0;
  }
  if (compareLarge || (argc==4 && std::string(argv[1])=="--compare")) {
    const auto reference=weights(argv[2],0,compareLarge);
    const auto candidate=weights(argv[3],0,compareLarge);
    compareWeights(reference,candidate);
    return 0;
  }
  check(argc<=2 || large || wide || reply || chat_start || mixed || mixComparison || device || extended || answers || resume || baseSftResume || training || measure || verify || create || (argc==4 && std::string(argv[1])=="--pair"),
        "Usage: audit [trial-directory | (--pair | --pair-7m) weights tokenizer | (--compare | --compare-7m) reference candidate | --tokens COST.TSV TOKENS.DD | "
        "--lessons TRAIN.TSV | --wide WIDE.TSV [directory] | (--reply | --chat-start) WIDE.TSV directory | --mix MIX.TSV directory | --mix-compare MIX.TSV uniform balanced | --device directory | --extended directory | --recall directory | --recall-wide directory | (--resume | --pretrain-resume | --sft-resume) first second | --frames FRAMES.BIN | (--manifest | --framed) weights tokenizer MODEL.AP]");
  auto tok=read("weights/elijah_bpe.bin",0x438c6d9da6454555ULL);
  Bpe bpe(tok);
  if (baseSftResume) {
    sftRestart(bpe,argv[2],argv[3]);
    return 0;
  }
  if (reply || chat_start || mixed || mixComparison) {
    std::vector<std::vector<int>> sequences;
    std::vector<std::string> domains;
    const auto positions=lessons(bpe,argv[2],&sequences,true,mixed || mixComparison,&domains);
    std::vector<size_t> lengths;
    for (const auto &ids:sequences) {
      bool in_reply=false;
      // sampled() subtracts one when converting each sequence size to targets.
      size_t length=1;
      for (int token:ids) {
        if (in_reply) ++length;
        if (token==2) in_reply=true;
        if (token==3) in_reply=false;
      }
      check(length>1 && !in_reply,"Invalid reply framing");
      lengths.push_back(length);
    }
    if (mixComparison) {
      compareMix(positions,lengths,domains,argv[3],argv[4]);
      return 0;
    }
    const auto dataset=fnv64(read(argv[2]));
    constexpr auto version=0x02325446535041ULL;
    const auto initial=reply?0x7092892d3fe18bb6ULL:0x9ba5e0cb0028adc6ULL;
    verifyRun(lengths,argv[3],mixed?"MIXMID":(reply?"AMID":"WMID"),
              96,192,15,15,dataset,version,initial);
    verifyRun(lengths,argv[3],mixed?"MIX":(reply?"ANSWER":"WARM"),
              192,192,15,15,dataset,version,initial);
    return 0;
  }
  if (wide) {
    const auto lengths=lessons(bpe,argv[2],nullptr,true);
    if (argc==4) {
      const auto id=fnv64(read(argv[2]));
      verifyRun(lengths,argv[3],"MID",96,192,15,15,id);
      verifyRun(lengths,argv[3],"WIDE",192,192,15,15,id);
    }
    return 0;
  }
  if (device) {
    const auto lengths=lessons(bpe,"learn/TRAIN.TSV");
    verifyRun(lengths,argv[2],"ONE",1,2,4,4);
    verifyRun(lengths,argv[2],"TWO",2,2,4,4);
    return 0;
  }
  if (extended) {
    const auto lengths=lessons(bpe,"learn/TRAIN.TSV");
    verifyRun(lengths,argv[2],"MID",96,192,15,15);
    verifyRun(lengths,argv[2],"TWICE",192,192,15,15);
    return 0;
  }
  if (answers) {
    recall(bpe,argv[2],more);
    return 0;
  }
  if (resume) {
    restart(lessons(bpe,"learn/TRAIN.TSV"),argv[2],argv[3]);
    return 0;
  }
  if (training) {
    lessons(bpe,argv[2]);
    return 0;
  }
  if (verify) {
    frames(bpe,read(argv[2]));
    return 0;
  }
  if (measure) {
    tokens(bpe,read(argv[2]),read(argv[3]));
    return 0;
  }
  if (create || argc==4) {
    check(read(argv[3])==tok,"Tokenizer mismatch");
    const auto model=weights(argv[2],0,large);
    if (create) manifest(argv[4],model,tok,framed);
    std::cout<<"Verified original BPE and "<<(large?"7,345,472":"1,509,696")<<" finite F64 weights\n";
    return 0;
  }
  weights("weights/elijah_sft_2048.bin",0x9ba5e0cb0028adc6ULL);
  auto bible=read("data/BIBLE.TXT",0x9873834eb32df872ULL);
  auto qa=read("data/QNA.TXT",0x558ee48891ff8abfULL);
  check(bible.size()==4164671,"Unexpected corpus size");
  const auto tokens=bpe.count(bible);
  std::cout<<tokens<<" corpus tokens, ";
  const auto lengths=originalQaLengths(bpe,qa);
  check(tokens==1513113,"Different Bible training input");
  std::cout<<"Expected SFT targets: trial "<<sampled(lengths,1,2,2)
           <<", full recipe "<<sampled(lengths,150,30,15)<<'\n';
  for (auto sample:{"DocPhoto","MAlloc","I64","->","!=","::/Misc/Bible.TXT.Z","~/Sight.BMP","<|end|>"})
    std::cout<<sample<<"  "<<bpe.count(sample)<<" tokens\n";
  if (argc==2) {
    fs::path dir=argv[1];
    check(read(dir/"TRY.BPE")==tok,"Tokenizer mismatch");
    auto base=weights(dir/"BASE.BIN"),yarn=weights(dir/"LONG.BIN"),sft=weights(dir/"TUNED.BIN");
    check(base!=yarn && yarn!=sft && base!=sft,"Repeated checkpoint");
  }
} catch (const std::exception &e) {
  std::cerr<<e.what()<<'\n';
  return 1;
}
