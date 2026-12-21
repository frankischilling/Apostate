// Check the DolDoc targets against four files copied from the same OS disk.
#include <algorithm>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <iterator>
#include <regex>
#include <stdexcept>
#include <string>
#include <string_view>

namespace fs=std::filesystem;

static void check(bool result,std::string_view message)
{
  if (!result) throw std::runtime_error(std::string(message));
}

static std::string read(const fs::path &path)
{
  std::ifstream file(path,std::ios::binary);
  check(bool(file),"Cannot read "+path.string());
  return {std::istreambuf_iterator<char>(file),{}};
}

int main(int argc,char **argv)
try {
  const bool guides=argc==4 && std::string_view(argv[1])=="--guides";
  const bool runtime=argc==4 && std::string_view(argv[1])=="--runtime";
  if (guides || runtime) { ++argv; --argc; }
  check(argc==3,"Usage: sources [--guides | --runtime] report.DD directory-of-installed-files");
  const auto log=read(argv[1]);
  const fs::path dir=argv[2];
  auto count=[&](std::string_view s,int expected) {
    int n=0;
    for (size_t p=0;(p=log.find(s,p))!=log.npos;p+=s.size()) ++n;
    check(n==expected,"Unexpected count for "+std::string(s));
  };
  auto verify_line=[&](std::string_view path,std::string_view needle,int times) {
    const auto source=read(dir/fs::path(path).filename());
    const auto pos=source.find(needle);
    check(pos!=source.npos,"Missing installed line in "+std::string(path));
    const auto line=1+std::count(source.cbegin(),source.cbegin()+pos,'\n');
    count(std::string(path)+","+std::to_string(line)+"\"$",times);
  };
  if (runtime) {
    count("Apostate>$FG$",25);
    count("Apostate closed.",16);
    count("A=\"FI:",0);
    count("A=\"FL:",25);
    verify_line("/Compiler/RuntimeHeaders.UCPP","\"FileRead\"",6);
    verify_line("/Compiler/RuntimeHeaders.UCPP","\"DCNew\"",5);
    verify_line("/Compiler/RuntimeHeaders.UCPP","\"Sleep\"",3);
    verify_line("/Compiler/RuntimeHeaders.UCPP","\"Snd\"",3);
    verify_line("/Compiler/RuntimeHeaders.UCPP","\"DocPrint\"",2);
    verify_line("/Compiler/RuntimeMemory.inc","\"CAlloc\"",5);
    verify_line("/Compiler/RuntimeUtils.inc","\"StrLen\"",1);
    std::cout<<"Checked 25 declaration links against the installed files\n";
    return 0;
  }
  if (guides) {
    count("Apostate>$FG$",15);
    count("Title, exact excerpt, duplicate phrase and changed-file checks passed.",1);
    count("Which installed guide or source do you mean?",2);
    count("I could not find that phrase on a plain line in this guide.",1);
    count("Apostate closed.",1);
    count("A=\"FI:",5);
    count("A=\"FL:",7);
    count("/Doc/FileMgr.DD\"$",2);
    count("/Doc/Mouse.DD.Z\"$",1);
    count("/Demo/Carry.HC\"$",2);
    check(log.find("/Demo/Carry.HC\");\n")!=log.npos && !read(dir/"Carry.HC").empty(),
          "Missing editor command or installed example");

    verify_line("/Doc/FileMgr.DD","$ID,2$Edit Plain Text File.",2);
    verify_line("/Doc/FileMgr.DD","$ID,2$Mount ISO.C file.",2);
    count("From the installed guide\nEdit Plain Text File.\n",1);
    count("From the installed guide\nMount ISO.C file.\n",1);
    verify_line("/Doc/Mouse.DD.Z","$LK,\"ms.pos.z\",A=\"MN:ms\"$ is the wheel.",1);
    const auto mouse=read(dir/"Mouse.DD.Z");
    const auto mouse_line=mouse.substr(0,mouse.find_first_of("\r\n"));
    check(mouse_line.starts_with("$WW,1$"),"Different mouse guide header");
    const auto visible=std::regex_replace(mouse_line.substr(6),
      std::regex(R"tag(\$LK,"([^"]+)",A="[^"]*"\$)tag"),"$1");
    count("From the installed guide\n"+visible+"\n",1);
    verify_line("/Compiler/RuntimeHeaders.UCPP","\"WebCamWindow\"",2);
    std::cout<<"Checked 15 replies, 12 links and 3 excerpts against the installed files\n";
    return 0;
  }
  count("Apostate>$FG$",14);
  count("DocPhoto;\n",1);
  count("DocPhoto(,\"~/Sight.BMP\");",1);
  count("#include \"WebCam.HC\"",1);
  count("Click the X",1);
  count("PhotoBooth captures in the current terminal.",1);
  count("#include \"~/Snippets/PhotoBooth.HC\"",1);
  count("Did you mean DocPhoto?",2);
  count("Which command or filename do you mean?",2);
  count("Give me the BMP filename in Home, without a folder name.",1);
  count("Apostate closed.",1);
  count("A=\"FI:",8);
  count("A=\"FL:",3);
  count("/Doc/WebCam.DD\"$",7);
  count("/Demo/Carry.HC\"$",1);
  count("/Compiler/RuntimeBMP.inc,",2);
  count("/Compiler/RuntimeHeaders.UCPP,",1);

  const auto guide=read(dir/"WebCam.DD");
  for (auto s:{"DocPhoto;","DocPhoto(,\"~/Sight.BMP\");","Click the X",
              "play music","#include \"WebCam.HC\"","#include \"~/Snippets/PhotoBooth.HC\""})
    check(guide.find(s)!=guide.npos,"Missing guide evidence");
  check(!read(dir/"Carry.HC").empty(),"Empty example");
  const auto header=read(dir/"RuntimeHeaders.UCPP");
  const auto bmp=read(dir/"RuntimeBMP.inc");
  size_t pos=0;
  while ((pos=log.find("A=\"F",pos))!=log.npos) {
    pos+=4;
    const char type=log[pos++];
    check((type=='L' || type=='I') && log.at(pos++)==':',"Bad link type");
    const auto end=log.find('"',pos);
    check(end!=log.npos && log.at(end+1)=='$',"Unterminated link");
    const auto target=log.substr(pos,end-pos);
    check(target.size()>3 && target[1]==':' && target[2]=='/' &&
          (target[0]==':' || (target[0]>='A' && target[0]<='Z')),"Invalid drive path");
    const auto path=target.substr(2);
    if (type=='I') {
      check(path=="/Doc/WebCam.DD" || path=="/Demo/Carry.HC","Wrong file link");
    } else {
      const auto comma=path.find(',');
      check(comma!=path.npos,"Missing line");
      const auto file=path.substr(0,comma);
      const bool photo=file=="/Compiler/RuntimeBMP.inc";
      check(photo || file=="/Compiler/RuntimeHeaders.UCPP","Wrong declaration file");
      const auto &text=photo ? bmp : header;
      const auto number=std::stoul(path.substr(comma+1));
      check(number>0 && number<100000 && path.substr(comma+1)==std::to_string(number),
            "Bad source line");
      size_t start=0;
      for (size_t i=1;i<number;i++) {
        start=text.find('\n',start);
        check(start!=text.npos,"Line beyond file");
        ++start;
      }
      const auto row=text.substr(start,text.find('\n',start)-start);
      check(row.find(photo ? "\"DocPhoto\"" : "\"WebCamWindow\"")!=row.npos,
            "Line misses the declaration");
    }
    pos=end;
  }
  std::cout<<"Checked 14 replies, 8 file links and 3 declaration links\n";
} catch (const std::exception &e) {
  std::cerr<<e.what()<<'\n';
  return 1;
}
