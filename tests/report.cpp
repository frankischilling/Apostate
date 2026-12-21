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
  if (!ok) throw std::runtime_error("Incomplete or invalid TEST.HC report");
}

double median(std::vector<double> series)
{
  require(series.size()==4);
  std::sort(series.begin()+1,series.end());
  return series[2];
}

void report(const char *path)
{
  std::ifstream input(path);
  std::string line;
  int64_t hz=0;
  int rows=0;
  std::array<Samples,2> samples;
  while (std::getline(input,line)) {
    auto pos=line.find(" CPUs, TSC ");
    if (pos!=std::string::npos) {
      require(!hz && !rows);
      std::istringstream freq(line.substr(pos+11));
      std::string unit;
      require((freq>>hz>>unit) && hz>0 && unit=="Hz");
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
      auto &s=samples[rows++%2];
      s.latency.push_back(1000.0*first/hz);
      s.rate.push_back(50.0*hz/ticks);
    }
  }
  require(input.eof() && rows==8);
  std::cout<<path<<" at "<<hz<<" Hz\n"<<std::fixed<<std::setprecision(3);
  for (int i=0;i<2;i++)
    std::cout<<(i ? 1920 : 0)<<" prefill, "<<median(samples[i].latency)
             <<" ms to first sample, "<<median(samples[i].rate)<<" tokens/s\n";
}

int main(int argc,char **argv)
try {
  if (argc==1) throw std::runtime_error("Usage: report RESULT.DD [...]");
  for (int i=1;i<argc;i++) report(argv[i]);
} catch (const std::exception &e) {
  std::cerr<<e.what()<<'\n';
  return 1;
}
