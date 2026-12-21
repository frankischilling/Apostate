// Use a fresh test directory. The training save stays separate from chat.
#include "LONG.HC"
#define AP_SEED
#include "REPLAY.HC"

U0 ApSeedCheck()
{
  I64 v,n;
  if (mp_cnt<4 || !ApBpe("elijah_bpe.bin") ||
      ApPairId(,,,&v)!=0x4B2D2F7E59DD66EC || v!=2 ||
      ApId("elijah_yarn.bin",12077624)!=0x7092892D3FE18BB6 ||
      ApId("TRAIN.TSV",13349)!=0x969898779514AD4F ||
      FileFind("SINGLE.BIN") || FileFind("SINGLE.DD") ||
      FileFind("PREC.DD") || ApReports()) {
    "Check CPUs, model files, training text and output paths.\n";
    return;
  }
  ApReplay;
  if (ApReports()!=14) return;
  ExeFile("PREC.HC");
  if (!FileFind("PREC.DD")) return;
  DocClear(,1);
  n=ApFineTune("TRAIN.TSV","elijah_yarn.bin","SINGLE.BIN",1,4,4,0.003);
  if (!n) {
    "Check training output.\n";
    return;
  }
  ApSave("SINGLE.DD");
  if (FileFind("SINGLE.DD") && FileFind("SINGLE.BIN") && ApReports()==14)
    "Found 17 of 17 outputs. Keep this folder for verification.\n";
}
ApSeedCheck;
