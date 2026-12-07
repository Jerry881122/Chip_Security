#include <openssl/conf.h>
#include <openssl/evp.h>
#include <openssl/err.h>

#include "debug.h"

int evp_aes_ecb_clr(
   const int           encrypt    ,
   const int           sizeof_key ,
   const int           sizeof_iv  ,
   const int           sizeof_din ,
   const int           sizeof_dout,
   const unsigned char *key       ,
   const unsigned char *iv        ,
   const unsigned char *din       ,
         unsigned char *dout      
   ){
   
   int               i      ;
   int               tmp_len;//temp value, no use in ecb
   int               clr_blk;

   EVP_CIPHER_CTX    ctx    ;//cipher context
   const EVP_CIPHER  *cipher;//cipher type
   
   unsigned char dinecb[sizeof_din];
   unsigned char doutecb[sizeof_din];
   int           sizeof_ecb;

   //dout = malloc(sizeof_dout);

   /////////////////////////////////////////
   // check input
   /////////////////////////////////////////
   if     (sizeof_key == 32){ DBG_INFO("aes_256_ecb_clr"); }
   else if(sizeof_key == 24){ DBG_INFO("aes_192_ecb_clr"); }
   else if(sizeof_key == 16){ DBG_INFO("aes_128_ecb_clr"); }
   else{
      DBG_ERROR("\nerror key size\n");
      return 0;
   }
   
   if     (encrypt == 1){ DBG("_enc\n");  }
   else if(encrypt == 0){ DBG("_dec\n");  }
   else{
      DBG("\n");
      DBG_ERROR("error encrypt value\n");
      return 0;
   }


   /////////////////////////////////////////
   // print input
   /////////////////////////////////////////
   DBG_INFO(" key [%0d]= ",sizeof_key );  for( i=0 ; i<sizeof_key ;  i++){DBG("%02x",key [i] );} DBG("\n");
   DBG_INFO(" din [%0d]= ",sizeof_din );  for( i=0 ; i<sizeof_din ;  i++){DBG("%02x",din [i] );} DBG("\n");   
 //DBG_INFO("dout[%0d]= ",sizeof_dout);  for( i=0 ; i<sizeof_dout;  i++){DBG("%02x",dout[i] );} DBG("\n");   


   /////////////////////////////////////////
   // call EVP API
   /////////////////////////////////////////
   /*
    * Select cipher according to key length
    */
   if     (sizeof_key == 32){ cipher = EVP_aes_256_ecb(); }
   else if(sizeof_key == 24){ cipher = EVP_aes_192_ecb(); }
   else                     { cipher = EVP_aes_128_ecb(); }
   
   clr_blk = sizeof_din % 16;
   sizeof_ecb = sizeof_din-clr_blk;


   if(clr_blk == 0) for(i=0;i<sizeof_din;i++) {dinecb[i] = din[i];}
   else             for(i=0;i<sizeof_ecb;i++) {dinecb[i] = din[i];}                    
   //DBG_INFO("dinecb [%0d]= ",sizeof_din );  for( i=0 ; i<sizeof_ecb ;  i++){DBG("%02x",dinecb [i] );} DBG("\n"); 

   /*
    * Initialise the encryption operation. IMPORTANT - ensure you use a key
    * and IV size appropriate for your cipher
    */
   if(encrypt){ if(1 != EVP_EncryptInit(&ctx, cipher, key, iv)){ DBG_ERROR("context init fail\n"); return 0;}}
   else       { if(1 != EVP_DecryptInit(&ctx, cipher, key, iv)){ DBG_ERROR("context init fail\n"); return 0;}}

   /*
    * Provide the message to be encrypted, and obtain the encrypted output.
    * EVP_EncryptUpdate can be called multiple times if necessary
    */
   if(encrypt){ if(1 != EVP_EncryptUpdate(&ctx, doutecb, &tmp_len, dinecb, sizeof_ecb)){ DBG_ERROR("context update fail\n"); return 0;}}
   else       { if(1 != EVP_DecryptUpdate(&ctx, doutecb, &tmp_len, dinecb, sizeof_ecb)){ DBG_ERROR("context update fail\n"); return 0;}}
   
   //DBG_INFO("doutecb [%0d]= ",sizeof_ecb );  for( i=0 ; i<sizeof_ecb ;  i++){DBG("%02x",doutecb [i] );} DBG("\n"); 



   for (i=0;i<sizeof_ecb;i++){dout[i] = doutecb[i];} 
   for (i=0;i<clr_blk;i++)   {dout[sizeof_ecb + i] = din[sizeof_ecb + i];}

   /////////////////////////////////////////
   // print output
   /////////////////////////////////////////
 //DBG_INFO("key [%0d]= ",sizeof_key );  for( i=0 ; i<sizeof_key ;  i++){DBG("%02x",key [i] );} DBG("\n");
 //DBG_INFO("din [%0d]= ",sizeof_din );  for( i=0 ; i<sizeof_din ;  i++){DBG("%02x",din [i] );} DBG("\n");   
   DBG_INFO("dout[%0d]= ",sizeof_dout);  for( i=0 ; i<sizeof_dout;  i++){DBG("%02x",dout[i] );} DBG("\n");   



   return 1;//success
}
