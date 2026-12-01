#ifndef GOW3_SFO_H
#define GOW3_SFO_H
#include <stdint.h>
#include <stddef.h>
#include <string.h>
/* Read-only PSF metadata parser. Does not decrypt, load or execute game code. */
typedef struct { char title_id[10]; char version[6]; } G3Metadata;
static inline uint16_t g3u16(const uint8_t *p) {return (uint16_t)(p[0]|(p[1]<<8));}
static inline uint32_t g3u32(const uint8_t *p) {return (uint32_t)p[0]|((uint32_t)p[1]<<8)|((uint32_t)p[2]<<16)|((uint32_t)p[3]<<24);}
static inline int g3digits(const char *p,size_t n) {for(size_t i=0;i<n;i++) if(p[i]<'0'||p[i]>'9') return 0;return 1;}
static inline int g3_parse_sfo(const uint8_t *p,size_t n,G3Metadata *out) {
    if (!p||!out||n<20||memcmp(p,"\0PSF",4)) return 0;
    memset(out,0,sizeof *out);
    uint32_t keys=g3u32(p+8), data=g3u32(p+12), count=g3u32(p+16);
    if(count>4096||keys<20+16*count||keys>data||data>n) return 0;
    int title=0, version=0;
    for(uint32_t i=0;i<count;i++){
        const uint8_t *e=p+20+16*i;
        uint32_t ko=g3u16(e), fmt=g3u16(e+2), len=g3u32(e+4), cap=g3u32(e+8), off=g3u32(e+12);
        if(ko>=data-keys||off>n-data||len>cap||cap>n-data-off) return 0;
        const char *k=(const char*)p+keys+ko;
        if(!memchr(k,0,data-keys-ko)) return 0;
        if(strcmp(k,"TITLE_ID")&&strcmp(k,"APP_VER")) continue;
        if(fmt!=0x0204||!len) return 0;
        const char *v=(const char*)p+data+off;
        const char *end=(const char*)memchr(v,0,len);
        if(!end) return 0;
        size_t sl=(size_t)(end-v);
        if(!strcmp(k,"TITLE_ID")) {
            if(title||sl!=9||memcmp(v,"CUSA",4)||!g3digits(v+4,5)) return 0;
            memcpy(out->title_id,v,9); title=1;
        } else {
            if(version||sl!=5||v[2]!='.'||!g3digits(v,2)||!g3digits(v+3,2)) return 0;
            memcpy(out->version,v,5); version=1;
        }
    }
    return title&&version;
}
static inline int g3_self_magic(const uint8_t *p,size_t n) {return p&&n>=4&&p[0]==0x4f&&p[1]==0x15&&p[2]==0x3d&&p[3]==0x1d;}
#endif
