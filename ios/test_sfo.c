#include "sfo.h"
#include <assert.h>
#include <stdio.h>
int main(void) {
 uint8_t b[100]={0}; G3Metadata m;
 memcpy(b,"\0PSF",4); b[8]=52; b[12]=72; b[16]=2;
 b[22]=4;b[23]=2;b[24]=10;b[28]=12;
 b[36]=9;b[38]=4;b[39]=2;b[40]=6;b[44]=8;b[48]=12;
 memcpy(b+52,"TITLE_ID\0APP_VER\0",17);
 memcpy(b+72,"CUSA01715",10); memcpy(b+84,"01.02",6);
 assert(g3_parse_sfo(b,sizeof b,&m));assert(!strcmp(m.title_id,"CUSA01715"));assert(!strcmp(m.version,"01.02"));
 for(size_t n=0;n<92;n++) assert(!g3_parse_sfo(b,n,&m));
 b[48]=250;assert(!g3_parse_sfo(b,sizeof b,&m));b[48]=12;
 b[72]='X';assert(!g3_parse_sfo(b,sizeof b,&m));b[72]='C';
 b[89]='X';assert(!g3_parse_sfo(b,sizeof b,&m));
 uint8_t self[]={0x4f,0x15,0x3d,0x1d};assert(g3_self_magic(self,4));assert(!g3_self_magic(self,3));
 puts("SFO/SELF: testes OK");return 0;
}
