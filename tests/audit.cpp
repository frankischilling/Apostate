// Check the original Elijah assets, a native trial or a single full-size save.
#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

namespace fs=std::filesystem;
using Bytes=std::string;

void check(bool ok,const std::string &message)
{
  if (!ok) throw std::runtime_error(message);
}

Bytes read(const fs::path &path,std::uint64_t expected=0)
{
  std::ifstream in(path,std::ios::binary);
  check(bool(in),"Cannot read "+path.string());
  Bytes s((std::istreambuf_iterator<char>(in)),{});
  std::uint64_t id=14695981039346656037ULL;
  for (unsigned char c:s) id=(id^c)*1099511628211ULL;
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

Bytes weights(const fs::path &path,std::uint64_t expected=0)
{
  auto s=read(path,expected);
  const std::array<std::uint64_t,7> header{0x484A494C45,1024,7,128,4,2,384};
  check(s.size()==56+1509696*8 && !std::memcmp(header.data(),s.data(),56),"Bad checkpoint layout");
  for (size_t i=56;i<s.size();i+=8)
    check(std::isfinite(field<double>(s,i)),"Non-finite weight");
  return s;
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
  size_t count(const std::string &s) const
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
    return ids.size();
  }
};

// Replay the sample selection in RunSftBatchWorker, independently of training.
std::uint64_t sampled(const std::vector<size_t> &lengths,int steps,int batch,int cores)
{
  std::uint64_t total=0;
  for (int i=0;i<cores;i++) {
    std::uint64_t x=424242+i*999983;
    for (int t=0;t<steps;t++)
      for (int j=i;j<batch;j+=cores) {
        x^=x>>12;
        x^=x<<25;
        x^=x>>27;
        total+=lengths[(x*2685821657736338717ULL)%lengths.size()]-1;
      }
  }
  return total;
}

int main(int argc,char **argv)
try {
  check(argc<=2 || (argc==4 && std::string(argv[1])=="--pair"),
        "Usage: audit [native-trial-directory | --pair weights tokenizer]");
  auto tok=read("weights/elijah_bpe.bin",0x438c6d9da6454555ULL);
  Bpe bpe(tok);
  if (argc==4) {
    check(read(argv[3])==tok,"Tokenizer mismatch");
    weights(argv[2]);
    std::cout<<"Verified original BPE, 1.5M header and 1,509,696 finite F64 weights\n";
    return 0;
  }
  weights("weights/elijah_sft_2048.bin",0x9ba5e0cb0028adc6ULL);
  auto bible=read("data/BIBLE.TXT",0x9873834eb32df872ULL);
  auto qa=read("data/QNA.TXT",0x558ee48891ff8abfULL);
  check(bible.size()==4164671 && qa.size()==58091,"Unexpected corpus size");
  const auto tokens=bpe.count(bible);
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
  std::cout<<tokens<<" corpus tokens, "<<pairs<<" pairs, "<<skipped<<" excluded, longest "<<longest<<'\n';
  check(tokens==1513113 && pairs==337 && !skipped,"Different training input");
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
