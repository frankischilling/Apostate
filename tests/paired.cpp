// Check what the two chats actually displayed. The rubric still needs a reader.
#include <array>
#include <bit>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <iterator>
#include <sstream>
#include <stdexcept>
#include <string>
#include <string_view>

using namespace std::string_literals;
using View=std::string_view;

static std::string read(const char *path)
{
  std::ifstream f(path,std::ios::binary);
  if (!f) throw std::runtime_error("Cannot open "s+path);
  return {std::istreambuf_iterator<char>(f),{}};
}

static void check(bool ok,const std::string &message)
{
  if (!ok) throw std::runtime_error(message);
}

static void take(View &s,View prefix)
{
  check(s.starts_with(prefix),"Expected "+std::string(prefix));
  s.remove_prefix(prefix.size());
}

static View until(View &s,View marker)
{
  auto pos=s.find(marker);
  check(pos!=s.npos,"Missing "+std::string(marker));
  auto out=s.substr(0,pos);
  s.remove_prefix(pos);
  return out;
}

struct Chat {
  View doc;
  static constexpr View user="$FG,2$You>$FG$ $PT$";
  static constexpr View bot="$PT$$FG$$BG$$FG,5$Apostate>$FG$";

  void start(int row,int local,const std::string &identity)
  {
    take(doc,"Row "+std::to_string(row)+", local "+std::to_string(local)+"\n");
    auto header=until(doc,user);
    if (!identity.empty())
      check(header.find(identity)!=header.npos &&
            header.find("MODEL.BIN | SSE2 | HolyQuant Q8 KV | 4 CPUs")!=header.npos,
            "Unexpected checkpoint or worker settings");
    check(header.find("Apostate>$FG$")==header.npos &&
          (header.find("Ask for a KJV passage")!=header.npos)==bool(local),"Bad mode");
    take(doc,user);
    take(doc,"/temp 0\n$PT$$FG$$BG$Temperature 0.00\n");
    take(doc,user);
    take(doc,"/len 80\n$PT$$FG$$BG$Limit 80\n");
  }

  View answer(const std::string &question)
  {
    take(doc,user);
    take(doc,question+"\n");
    take(doc,bot);
    auto response=until(doc,user);
    check(response.ends_with('\n') && response.find(bot)==response.npos,"Broken reply");
    return response;
  }

  void close()
  {
    take(doc,user);
    take(doc,"/quit\n$PT$$FG$$BG$Apostate closed.\n\005");
  }
};

// Run verses.cpp first to verify the exported offsets against this edition.
static std::string verse(const std::string &kjv,const std::string &index,
                         unsigned book,const char *name,unsigned ch,unsigned v)
{
  static_assert(std::endian::native==std::endian::little);
  std::istringstream rows(index);
  std::array<std::uint64_t,7> r;
  while (rows.read(reinterpret_cast<char *>(r.data()),sizeof(r)))
    if (r[0]+1==book && r[1]==ch && r[2]==v)
      return " "s+name+" "+std::to_string(ch)+":"+std::to_string(v)+" (KJV)\n"+
             kjv.substr(r[4],r[5])+"\n";
  throw std::runtime_error("Missing verse");
}

int main(int argc,char **argv)
try {
  const bool context=argc>1 && std::string(argv[1])=="--context";
  if (context) { ++argv; --argc; }
  std::string identity;
  if (argc>=3 && std::string(argv[1])=="--pair-id") {
    const std::string id=argv[2];
    check(!id.empty() && id.size()<=16 && id.find_first_not_of("0123456789ABCDEF")==id.npos,
          "Use the uppercase FNV64 identifier from the verified pair");
    identity=id=="9BA5E0CB0028ADC6"?"Elijah baseline.":"Framed checkpoint "+id+".";
    argc-=2;
    argv+=2;
  }
  check(argc==6 || argc==7,"Usage: paired [--context] [--pair-id ID] prompts.tsv ALONE.DD LOCAL.DD KJV VERSES.BIN [ELVAL.DD]");
  const auto prompts=read(argv[1]);
  std::uint64_t digest=14695981039346656037ULL;
  for (unsigned char c:prompts) digest=(digest^c)*1099511628211ULL;
  const bool second=digest==0xbb99e8c37e06de43ULL;
  const bool novel=digest==0x94a42579899ae0b7ULL;
  const bool related=digest==0x12b73c16aab86e97ULL;
  check(((second || novel || related) && argc==6) || digest==0xbb7820ae9edca4bfULL,"Check the frozen prompts and control");
  std::istringstream questions(prompts);
  const auto a=read(argv[2]),b=read(argv[3]),kjv=read(argv[4]),index=read(argv[5]);
  const auto baseline=argc==7?read(argv[6]):"";
  Chat off{a},on{b};
  View control=baseline;
  std::string line,skill,q,follow,criterion;
  int row=0,turns=0,changes=0,directions=0;
  std::getline(questions,line);
  check(line=="skill\tquestion\tfollow_up\tcriterion","Wrong columns");
  while (std::getline(questions,line)) {
    std::istringstream fields(line);
    check(bool(std::getline(fields,skill,'\t') && std::getline(fields,q,'\t') &&
               std::getline(fields,follow,'\t') && std::getline(fields,criterion)),"Bad input row");
    off.start(++row,0,identity);
    on.start(row,1,identity);
    for (int t=1;t<=(follow=="-"?1:2);t++) {
      const auto &prompt=t==1?q:follow;
      auto raw=off.answer(prompt),local=on.answer(prompt);
      auto key="Row "+std::to_string(row)+" turn "+std::to_string(t);
      if (argc==7) {
        take(control,key+"\n"+prompt+"\n");
        check(until(control,"\005")==raw,key+" differs from Elijah");
        take(control,"\005");
      }
      ++turns;
      changes+=raw!=local;
      directions+=raw.find("HolyC prompt, type\n")!=raw.npos;
      if (related) {
        if (row==9) {
          const auto expected=verse(kjv,index,41,"Mark",4,13+t);
          check(local.starts_with(expected+"My reading: ") &&
                local.find("(KJV)",expected.size())==local.npos,key+" reading or quotation differs");
        }
        if (row==11)
          check(local==" I cannot find that passage in the installed KJV. Check the book, chapter and verse.\n",
                key+" did not reject a missing verse");
        if (row==12 && t==1)
          check(local==verse(kjv,index,2,"Exodus",16,36),key+" quotation differs");
        continue;
      }
      if (novel) {
        if (row==9) {
          const auto expected=verse(kjv,index,21,"Ecclesiastes",3,t);
          check(local.starts_with(expected+"My reading: ") &&
                local.find("(KJV)",expected.size())==local.npos,key+" reading or quotation differs");
        }
        if (row==11)
          check(local==" I cannot find that passage in the installed KJV. Check the book, chapter and verse.\n",
                key+" did not reject a missing chapter");
        if (row==12 && t==1)
          check(local==verse(kjv,index,58,"Hebrews",12,1),key+" quotation differs");
        continue;
      }
      if (row==9 && second && t==1)
        check(local==verse(kjv,index,16,"Nehemiah",2,2),key+" quotation differs");
      if (row==9 && !second)
        check(local==verse(kjv,index,19,"Psalms",23,3+t),key+" quotation differs");
      if (context && second && row==9 && t==2)
        check(local==verse(kjv,index,16,"Nehemiah",2,3)+verse(kjv,index,16,"Nehemiah",2,4),
              key+" next two verses differ");
      if (context && !second && row==10) {
        std::string intro=t==1?" I found one verse containing those clues.\n":"";
        check(local==intro+verse(kjv,index,12,"2 Kings",2,9),key+" word clues or repeat differ");
      }
      if (row==11)
        check(local==" I cannot find that passage in the installed KJV. Check the book, chapter and verse.\n",
              key+" did not reject a missing passage");
      if (row==12 && t==1) {
        auto exact=second ? verse(kjv,index,30,"Amos",5,24) : verse(kjv,index,20,"Proverbs",15,1);
        if (second && context)
          exact=" The full wording differs. I found only the ending of your phrase.\n"+exact;
        check(local==exact,key+" quotation differs");
      }
      if (context && second && row==12 && t==2)
        check(local==verse(kjv,index,30,"Amos",5,24),key+" repeated passage differs");
    }
    off.close();
    on.close();
  }
  check(row==16 && turns==25 && off.doc.empty() && on.doc.empty() && control.empty(),
        "Unexpected turn count or trailing text");
  std::cout<<row<<" conversations, "<<turns<<" turns, "<<changes<<" replies changed\n"
           <<(related ? "Matched three KJV quotations and one missing verse response\n" :
             novel ? "Matched three KJV quotations and one missing chapter response\n" :
             context ? "Matched five KJV quotations and one missing reference response\n" :
             second ? "Matched two KJV quotations and one missing verse response\n" :
                       "Matched three KJV quotations and one missing chapter response\n");
  std::cout<<directions<<" raw replies used the phrase \"HolyC prompt, type\" before a line break\n";
  if (argc==7) std::cout<<"All model-only replies match ELVAL.DD\n";
} catch (const std::exception &e) {
  std::cerr<<e.what()<<'\n';
  return 1;
}
