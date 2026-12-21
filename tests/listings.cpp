// Compare the complete listings before writing any files. Only these seven
// reviewed, self-contained functions may enter the disposable guest test.
#include <array>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <iterator>
#include <stdexcept>
#include <string>

namespace fs=std::filesystem;

struct Exercise {
  std::string type,operation,initial,statement,inputs,answer;
  bool guarded;
};

const Exercise cases[]={
  {"I64","Sum","0","result+=values[i];","a[0]=7;a[1]=-2;a[2]=11;","16",false},
  {"I64","Sum","0","result+=values[i];","a[0]=7;a[1]=-2;a[2]=11;","16",true},
  {"F64","Sum","0.0","result+=values[i];","a[0]=2.5;a[1]=-0.5;a[2]=3.0;","5.0",true},
  {"F64","Product","1.0","result*=values[i];","a[0]=2.5;a[1]=-0.5;a[2]=3.0;","(-15.0/4.0)",true},
  {"I32","Product","1","result*=values[i];","a[0]=7;a[1]=-2;a[2]=11;","-154",true},
  {"U8","CountNonzero","0","if (values[i]!=0) result++;","a[0]=0;a[1]=4;a[2]=1;","2",false},
  {"U8","CountNonzero","0","if (values[i]!=0) result++;","a[0]=0;a[1]=4;a[2]=1;","2",true}
};

static std::string expected(const Exercise &e)
{
  const auto ret=e.type=="F64" ? "F64" : "I64";
  const std::string guard=e.guarded ? "  if (count<=0) return "+e.initial+";\n" : "";
  return std::string(ret)+" "+e.operation+e.type+"("+e.type+" *values,I64 count)\n"
         "{\n  I64 i;\n  "+ret+" result="+e.initial+";\n"+guard+
         "  for (i=0;i<count;i++)\n    "+e.statement+"\n  return result;\n}\n";
}

static std::string harness(const Exercise &e,const std::string &id,const std::string &fix)
{
  auto name=e.operation+e.type,runner="Test"+id;
  const auto setup=id=="2" ? fix : "  "+e.type+" a[3];\n  "+e.inputs+"\n";
  return "\nU0 "+runner+"()\n{\n"+setup+
         "  if ("+name+"(a,3)=="+e.answer+" && "+name+"(NULL,0)=="+e.initial+
         " && "+name+"(NULL,-1)=="+e.initial+")\n"
         "    \"PASS "+id+" "+name+"\\n\";\n"
         "  else \"FAIL "+id+" "+name+"\\n\";\n}\n"+runner+";\n";
}

int main(int argc,char **argv)
try {
  if (argc!=3) throw std::runtime_error("Usage: listings CODE.DD new-output-directory");
  std::ifstream input(argv[1],std::ios::binary);
  if (!input) throw std::runtime_error("Cannot read transcript");
  const std::string text(std::istreambuf_iterator<char>(input),{});
  const std::string marker="Put this function in your .HC file.\n";
  std::array<std::string,std::size(cases)> checked;
  size_t pos=0;
  for (size_t i=0;i<checked.size();i++) {
    const auto &e=cases[i];
    const auto found=text.find(marker,pos);
    if (found==text.npos) throw std::runtime_error("Missing exercise");
    const auto start=found+marker.size(),end=text.find("\n}\n",start);
    if (end==text.npos) throw std::runtime_error("Truncated exercise");
    pos=end+3;
    checked[i]=text.substr(start,pos-start);
    if (checked[i]!=expected(e))
      throw std::runtime_error("Unrecognized text in listing "+std::to_string(i+1));
  }
  if (text.find(marker,pos)!=text.npos || text.find("Apostate closed.",pos)==text.npos)
    throw std::runtime_error("Unexpected end of chat");
  const std::string fix="I64 a[3];\na[0]=7;\na[1]=-2;\na[2]=11;\n";
  const auto correction=text.find(fix,pos);
  if (correction==text.npos) throw std::runtime_error("Missing checked initializer correction");
  fs::path dir=argv[2];
  if (!fs::create_directory(dir)) throw std::runtime_error("Choose a new folder");
  for (size_t i=0;i<checked.size();i++) {
    const auto id=std::to_string(i+1);
    std::ofstream out(dir/("CASE"+id+".HC"),std::ios::binary);
    out<<checked[i]<<harness(cases[i],id,text.substr(correction,fix.size()));
    out.close();
    if (!out) throw std::runtime_error("Failed to save case "+id);
  }
  std::cout<<"Checked and copied "<<checked.size()<<" listings. Guest tests still required.\n";
} catch (const std::exception &e) {
  std::cerr<<e.what()<<'\n';
  return 1;
}
