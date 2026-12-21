// Check a guest export against the expanded installed KJV, without using
// the OS line table or the guest's parser.
#include <algorithm>
#include <array>
#include <bit>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <iterator>
#include <map>
#include <regex>
#include <stdexcept>
#include <string>
#include <string_view>
#include <vector>

using U64=std::uint64_t;

static U64 fingerprint(std::string_view s)
{
  U64 h=0xcbf29ce484222325ULL;
  for (unsigned char ch:s) h=(h^ch)*1099511628211ULL;
  return h;
}

struct Marker {
  U64 book,chapter,number,line,begin,body;
};

using Passages=std::map<std::array<U64,3>,std::string_view>;

static void transcript(const char *path,const Passages &kjv,bool context=false)
{
  std::ifstream file(path,std::ios::binary);
  if (!file) throw std::runtime_error("Missing READ.DD");
  const std::string text(std::istreambuf_iterator<char>{file},{});
  constexpr std::string_view prompt="Apostate>$FG$ ";
  constexpr std::string_view missing="I cannot find that passage in the installed KJV.";
  size_t pos=0,turn=0,quotes=0;
  std::string_view reply;
  auto expect=[&](std::string_view prefix) {
    if (reply.find("(KJV)")!=reply.npos) throw std::runtime_error("Unexpected quotation");
    pos=text.find(prompt,pos);
    if (pos==text.npos) throw std::runtime_error("Missing reply");
    ++turn;
    pos+=prompt.size();
    const auto end=text.find("$FG,2$You>",pos);
    reply=std::string_view(text).substr(pos,end-pos);
    if (!reply.starts_with(prefix)) throw std::runtime_error("Unexpected reply "+std::to_string(turn));
  };
  auto passage=[&](U64 book,const std::string &name,U64 c,U64 first,U64 last,bool note=false) {
    expect(name);
    for (U64 i=first;i<=last;i++) {
      auto heading=name+" "+std::to_string(c)+":"+std::to_string(i)+" (KJV)\n";
      if (i!=first) heading=" "+heading;
      auto expected=heading+std::string(kjv.at({book-1,c,i}))+"\n";
      if (!reply.starts_with(expected))
        throw std::runtime_error("Quotation differs on turn "+std::to_string(turn)+" at "+heading);
      reply.remove_prefix(expected.size());
      ++quotes;
    }
    if (note && !reply.starts_with("My reading: ")) throw std::runtime_error("Missing interpretation");
  };
  if (context) {
    passage(32,"Jonah",1,3,3);
    passage(32,"Jonah",1,4,5);
    passage(32,"Jonah",1,3,3);
    passage(32,"Jonah",1,3,3);
    expect("Which chapter and verse do you mean in that book?");
    expect("The full wording differs. More than one verse has that ending.\n"
           " I find those words in Matthew 14:32 and Mark 4:37.");
    expect("I cannot find that wording in ");
    expect("Which passage shall I continue?");
    const std::string intro="I found one verse containing those clues.\n Genesis 25:33 (KJV)\n";
    expect(intro+std::string(kjv.at({0,25,33}))+"\n");
    reply={};
    ++quotes;
    passage(20,"Proverbs",27,17,17,true);
    passage(20,"Proverbs",27,17,17,true);
    passage(66,"Revelation",22,21,21);
    expect(missing);
    expect("Which passage shall I continue?");
  } else {
    passage(11,"1 Kings",19,12,12,true);
    passage(11,"1 Kings",19,10,11,true);
    expect(missing);
    passage(43,"John",11,35,35,true);
    passage(62,"1 John",1,1,2);
    passage(43,"John",11,35,35);
    expect("I find those words in Genesis 1:1 and Judges 7:19.");
    passage(1,"Genesis",1,1,1);
    expect(missing);
    passage(19,"Psalms",23,1,6);
    passage(66,"Revelation",22,21,21);
    expect(missing);
    expect(missing);
    expect(missing);
    passage(43,"John",3,16,16);
    expect("Please give one verse or ");
    expect("Which book do you mean?");
    passage(43,"John",3,1,8);
    passage(43,"John",3,9,9);
    passage(42,"Luke",10,30,37,true);
    passage(42,"Luke",10,25,29);
    passage(2,"Exodus",1,2,4);
    expect("Which passage shall I continue?");
    expect("the word of eth in ti");
  }
  if (text.find(prompt,pos)!=text.npos || text.find("(KJV)",pos)!=text.npos ||
      text.find("Apostate closed.",pos)==text.npos)
    throw std::runtime_error("Unexpected transcript ending");
  std::cout<<"Checked "<<turn<<" scripted responses and "<<quotes<<" printed verses\n";
}

static void quotations(const char *path,const Passages &kjv)
{
  std::ifstream file(path,std::ios::binary);
  if (!file) throw std::runtime_error("Cannot read transcript");
  const std::string text(std::istreambuf_iterator<char>{file},{});
  constexpr std::string_view books[]={
    "Genesis","Exodus","Leviticus","Numbers","Deuteronomy",
    "Joshua","Judges","Ruth","1 Samuel","2 Samuel",
    "1 Kings","2 Kings","1 Chronicles","2 Chronicles","Ezra",
    "Nehemiah","Esther","Job","Psalms","Proverbs",
    "Ecclesiastes","Song of Songs","Isaiah","Jeremiah","Lamentations",
    "Ezekiel","Daniel","Hosea","Joel","Amos",
    "Obadiah","Jonah","Micah","Nahum","Habakkuk",
    "Zephaniah","Haggai","Zechariah","Malachi","Matthew",
    "Mark","Luke","John","Acts","Romans",
    "1 Corinthians","2 Corinthians","Galatians","Ephesians","Philippians",
    "Colossians","1 Thessalonians","2 Thessalonians","1 Timothy","2 Timothy",
    "Titus","Philemon","Hebrews","James","1 Peter",
    "2 Peter","1 John","2 John","3 John","Jude",
    "Revelation",
  };
  const std::regex heading(R"((?:Apostate>\$FG\$|\n) ?([1-3]? ?[A-Za-z][A-Za-z ]*) ([0-9]+):([0-9]+) \(KJV\)\n)");
  size_t verified=0,total=0;
  for (size_t pos=0;(pos=text.find(" (KJV)\n",pos))!=text.npos;pos+=7) ++total;
  for (std::sregex_iterator it(text.begin(),text.end(),heading),end;it!=end;++it) {
    const auto &entry=*it;
    const auto name=entry[1].str();
    const auto book=std::find(std::begin(books),std::end(books),name);
    if (book==std::end(books)) throw std::runtime_error("Unknown printed book "+name);
    const auto chapter=std::stoull(entry[2]),number=std::stoull(entry[3]);
    const auto verse=kjv.at({static_cast<U64>(book-std::begin(books)),chapter,number});
    const size_t start=entry.position()+entry.length();
    if (text.compare(start,verse.size(),verse) || text.at(start+verse.size())!='\n')
      throw std::runtime_error("Quotation differs in "+name+" "+entry[2].str()+":"+entry[3].str());
    ++verified;
  }
  if (!verified || verified!=total) throw std::runtime_error("Missing or malformed quotation");
  std::cout<<"Matched "<<verified<<" printed verses in "<<path<<'\n';
}

int main(int argc,char **argv)
try {
  static_assert(std::endian::native==std::endian::little);
  const bool quote_mode=argc>1 && std::string_view(argv[1])=="--quotes";
  if (quote_mode) { ++argv; --argc; }
  if (argc<3 || (quote_mode?argc<4:argc>5))
    throw std::runtime_error("Usage: verses [--quotes] expanded-kjv VERSES.BIN [report.DD ...]");
  std::ifstream in(argv[1],std::ios::binary),rows(argv[2],std::ios::binary);
  if (!in || !rows) throw std::runtime_error("Missing KJV or guest export");
  const std::string text(std::istreambuf_iterator<char>{in},{});
  const std::string_view src(text);
  if (fingerprint(src)!=0x4d1282113e9d42c1ULL)
    throw std::runtime_error("Unexpected text edition");
  const std::regex marker(R"(\b(\d+):(\d+)\s+)");
  std::vector<Marker> index;
  Passages kjv;
  U64 books=0,chapters=0,line=1,previous=0;
  for (std::sregex_iterator it(text.begin(),text.end(),marker),end;it!=end;++it) {
    const auto &m=*it;
    const U64 c=std::stoull(m[1]),v=std::stoull(m[2]),pos=m.position();
    if (v==1) {
      ++chapters;
      if (c==1) ++books;
    }
    line+=std::count(text.begin()+previous,text.begin()+pos,'\n');
    previous=pos;
    index.push_back({books-1,c,v,line,pos,pos+m.length()});
  }
  if (books!=66 || chapters!=1189 || index.size()!=31102)
    throw std::runtime_error("Unexpected book, chapter or verse count");
  for (size_t i=0;i<index.size();++i) {
    const auto &m=index[i];
    auto end=src.size();
    if (i+1<index.size() && index[i+1].book==m.book) end=index[i+1].begin;
    else {
      // Three blank lines precede a book heading. The two testaments
      // also have their own end notices before the next heading.
      end=std::min(src.find("\n\n\n\n",m.body),src.find("\n\nEnd of the Project",m.body));
    }
    if (end>src.size() || end<=m.body) throw std::runtime_error("Missing book boundary");
    auto verse=src.substr(m.body,end-m.body);
    verse=verse.substr(0,verse.find_last_not_of(" \t\r\n")+1);
    kjv.emplace(std::array{m.book,m.chapter,m.number},verse);
    std::array<U64,7> expected{m.book,m.chapter,m.number,m.line,m.body,verse.size(),fingerprint(verse)};
    std::array<U64,7> got{};
    if (!rows.read(reinterpret_cast<char *>(got.data()),sizeof(got)) || got!=expected) {
      std::cerr<<"Mismatch at book "<<m.book+1<<" "<<m.chapter<<":"<<m.number<<'\n';
      for (size_t j=0;j<got.size();++j)
        if (got[j]!=expected[j]) std::cerr<<"Column "<<j<<": "<<got[j]<<" vs "<<expected[j]<<'\n';
      return 1;
    }
  }
  if (rows.peek()!=std::char_traits<char>::eof()) throw std::runtime_error("Extra guest rows");
  std::cout<<"Matched "<<index.size()<<" verses, "<<chapters<<" chapters and "<<books<<" books\n";
  if (quote_mode) {
    for (int i=3;i<argc;i++) quotations(argv[i],kjv);
  } else {
    if (argc>=4) transcript(argv[3],kjv);
    if (argc==5) transcript(argv[4],kjv,true);
  }
} catch (const std::exception &e) {
  std::cerr<<e.what()<<'\n';
  return 1;
}
