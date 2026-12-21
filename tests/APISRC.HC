#include "BIND.HC"

Bool ApExportApiSource(U8 *from,U8 *to)
{
  I64 size=0;
  U8 *text=FileRead(from,&size);
  Bool ok=text && size>0 && ApCopyPairFile(to,text,size);
  Free(text);
  return ok;
}

if (!FileFind("RuntimeHeaders.UCPP") &&
    !FileFind("RuntimeMemory.inc") && !FileFind("RuntimeUtils.inc") &&
    ApExportApiSource("::/Compiler/RuntimeHeaders.UCPP","RuntimeHeaders.UCPP") &&
    ApExportApiSource("::/Compiler/RuntimeMemory.inc","RuntimeMemory.inc") &&
    ApExportApiSource("::/Compiler/RuntimeUtils.inc","RuntimeUtils.inc"))
  "Copied and verified three installed runtime declaration files.\n";
else "Use a fresh folder with all three installed runtime declaration files.\n";
