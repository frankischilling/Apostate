// Check the DolDoc serialization, including the markup escape for a dollar.
#include <fstream>
#include <iostream>
#include <iterator>
#include <stdexcept>
#include <string>

static std::string read(const char *path)
{
  std::ifstream file(path,std::ios::binary);
  if (!file) throw std::runtime_error("Cannot open "+std::string(path));
  return {std::istreambuf_iterator<char>(file),{}};
}

static std::string answer(const char *path)
{
  const auto text=read(path);
  if (!text.starts_with("MODEL.BIN | ") || text.find(" | 4 CPUs\n")==text.npos)
    throw std::runtime_error("Wrong model or CPU count");
  size_t pos=0;
  for (auto s:{"$PT$/temp 0\n","$PT$/len 8\n","$PT$What is love?\n","Apostate>$FG$",
              "$PT$/cpus\n","Last model reply used 4.\nWorkers stopped.\n",
              "$PT$/reset\n","Context cleared.\n","$PT$/quit\n","Apostate closed.\n"}) {
    pos=text.find(s,pos);
    if (pos==text.npos) throw std::runtime_error("Missing "+std::string(s));
  }
  const auto start=text.find("Apostate>$FG$");
  return text.substr(start,text.find("$FG,2$You>",start)-start);
}

int main(int argc,char **argv)
try {
  if (argc!=4) throw std::runtime_error("Usage: terminal BYTES.DD WINDOW.DD REOPEN.DD");
  std::string expected;
  const std::string digits="0123456789ABCDEF";
  for (int i=0;i<256;i++) {
    if (i=='$') expected+="$$";
    else if (i=='\t' || i=='\n' || (i>=32 && i<=126)) expected+=char(i);
    else expected+="\\x"+digits.substr(i>>4,1)+digits.substr(i&15,1);
  }
  if (read(argv[1])!=expected+"\n\005") throw std::runtime_error("Different byte rendering");
  if (answer(argv[2])!=answer(argv[3])) throw std::runtime_error("Different greedy replies");
  std::cout<<"Matched all 256 byte renderings and both child task replies\n";
} catch (const std::exception &e) {
  std::cerr<<e.what()<<'\n';
  return 1;
}
