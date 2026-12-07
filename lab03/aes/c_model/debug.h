#ifndef DEBUG_H
#define DEBUG_H   
   
   #define _DEBUG //turn on DBG_INFO
   
   #include <string.h> //include for strrcgr()
   #define __FILENAME__ (strrchr(__FILE__,'/') ? strrchr(__FILE__, '/') + 1 : __FILE__)
   #define DBG_ERROR(format,args...) printf("[%s:%d][ERROR] "format,__FILENAME__,__LINE__, ##args) 
   
   #ifdef _DEBUG
      #define DBG_INFO(format,args...) printf("[%s:%d] "format,__FILENAME__,__LINE__, ##args) 
      #define DBG(format,args...) printf(""format, ##args)
   #else
      #define DBG_INFO(args...) 
      #define DBG(args...)
   #endif

#endif // DEBUG_H Header
