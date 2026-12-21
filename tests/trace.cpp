// Compare the full printed functions to reviewed text before exporting
// exercises for an isolated VM. No other chat text enters the guest.
#include <filesystem>
#include <fstream>
#include <iostream>
#include <iterator>
#include <stdexcept>
#include <string>
#include <vector>

namespace fs=std::filesystem;
using std::string;

static void require(bool ok,const string &why)
{
  if (!ok) throw std::runtime_error(why);
}

static string load(const fs::path &p)
{
  std::ifstream in(p,std::ios::binary);
  require(bool(in),"Missing "+p.string());
  return string(std::istreambuf_iterator<char>(in),{});
}

struct Case {
  string type,op,expression;
  std::vector<int> values;
  int result;
  string matches;
  bool guard=false;
};

const Case examples[]={
  {"I32","CountPositive",">0",{8,-1,0,7},2," values[0] values[3]"},
  {"I32","CountZero","==0",{8,-1,0,7},1," values[2]"},
  {"I32","CountOdd","%2!=0",{3,-5,2,0},2," values[0] values[1]"},
  {"I32","CountEven","%2==0",{3,-5,2,0},2," values[2] values[3]"},
  {"I64","CountNegative","<0",{-7,2,-6,4,0},2," values[0] values[2]"},
  {"I64","CountNegative","<0",{3,0,2},0,"",true},
  {"U8","Sum","+",{250,8},258,""},
  {"U8","Product","*",{3,4,5},60,""},
  {"I64","CountNegative","<0",{-4,0,-1,3},2," values[0] values[2]"}
};

const string marker="Put this function in your .HC file.\n";

static string exercise(const Case &e,const string &chat,size_t &pos,int id)
{
  const string init=e.op=="Product"?"1":"0",name=e.op+e.type;
  const string action=e.op.starts_with("Count")?"if (values[i]"+e.expression+") result++;":
                                               "result"+e.expression+"=values[i];";
  const string expected="I64 "+name+"("+e.type+" *values,I64 count)\n{\n"
    "  I64 i;\n  I64 result="+init+";\n"+(e.guard?"  if (count<=0) return 0;\n":"")+
    "  for (i=0;i<count;i++)\n    "+action+"\n  return result;\n}\n";
  auto begin=chat.find(marker,pos);
  require(begin!=chat.npos,"Missing "+name);
  begin+=marker.size();
  auto printed=chat.substr(begin,expected.size());
  require(printed==expected,"Changed code in "+name);
  pos=begin+printed.size();
  string n=std::to_string(e.values.size()),result=std::to_string(e.result);
  const string trace=name+" returns "+result+" for "+n+" elements.\n"+
                     (e.matches.empty()?"":"Matches"+e.matches+".\n");
  const auto end=chat.find(marker,pos);
  require(chat.find(trace,pos)<end,"Trace differs for "+name);
  auto label=std::to_string(id);
  string run="U0 CheckTrace"+label+"()\n{\n  "+e.type+" v["+n+"];\n  I64 r;\n";
  for (size_t i=0;i<e.values.size();i++)
    run+="  v["+std::to_string(i)+"]="+std::to_string(e.values[i])+";\n";
  run+="  r="+name+"(v,"+n+");\n";
  if (e.op=="CountNegative") run+="  v[0]=1; v[1]=2; v[2]=3;\n";
  run+="  if (r=="+result+" && "+name+"(NULL,0)=="+init+" && "+name+"(NULL,-1)=="+init+
       (e.op=="CountNegative"?" && "+name+"(v,3)==0":"")+")\n"
       "    \"PASS "+label+" "+name+" returned %d\\n\",r;\n"
       "  else \"FAIL "+label+"\\n\";\n}\nCheckTrace"+label+";\n";
  return printed+run;
}

static string fix(const string &chat,const string &text,const string &expr,int id)
{
  const string before="Change it to\n",label=std::to_string(id);
  const auto found=chat.find(before+text);
  require(found!=chat.npos,"Missing reviewed correction "+label);
  return "U0 CheckFix"+label+"()\n{\n"+chat.substr(found+before.size(),text.size())+
         "  if ("+expr+") \"PASS "+label+" declarations\\n\";\n"
         "  else \"FAIL "+label+"\\n\";\n}\nCheckFix"+label+";\n";
}

int main(int argc,char **argv)
try {
  require(argc==4,"Usage: trace TRACE.DD LOCAL.DD new-directory");
  auto chat=load(argv[1]),local=load(argv[2]);
  std::vector<string> files;
  size_t pos=0;
  for (size_t i=0;i<std::size(examples);i++) {
    if (i==8) {
      require(chat.find(marker,pos)==chat.npos,"Extra exercise");
      pos=0;
    }
    files.push_back(exercise(examples[i],i==8?local:chat,pos,int(i+1)));
  }
  require(local.find(marker,pos)==local.npos,"Extra scored exercise");
  for (string part:{"CountNegativeI64 returns 0 for 0 elements.","Parity needs an integer array.",
                   "The running product is too large","Which shall I count first",
                   "I can sum the whole array","Apostate closed."})
    require(chat.find(part)!=chat.npos,"Missing "+part);
  int refused=0;
  for (size_t at=0;(at=chat.find("Give up to 16 whole numbers",at))!=chat.npos;at++) refused++;
  require(refused==5,"Unexpected list handling");
  files.push_back(fix(chat,"I32 top=-14;\nU8 step=6;\n","top== -14 && step==6",10));
  files.push_back(fix(chat,"U16 n=45;\nI64 left= -22;\n","n==45 && left== -22",11));
  files.push_back(fix(local,"I64 n=3;\nI64 m=2;\n","n==3 && m==2",12));
  fs::path out=argv[3];
  require(fs::create_directory(out),"Use a new folder");
  for (size_t i=0;i<files.size();i++) {
    std::ofstream stream(out/("T"+std::to_string(i+1)+".HC"),std::ios::binary);
    stream<<files[i];
    stream.close();
    require(bool(stream),"Could not write exercise");
  }
  std::cout<<"Verified nine functions and three corrections. Run the twelve tests separately.\n";
} catch (const std::exception &e) {
  std::cerr<<e.what()<<'\n';
  return 1;
}
