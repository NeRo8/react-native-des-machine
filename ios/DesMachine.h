#import <DesMachineSpec/DesMachineSpec.h>
#import <CommonCrypto/CommonCryptor.h>

@interface DesMachine : NSObject <NativeDesMachineSpec>

@property (nonatomic, strong) NSData *secretKey;
@property (nonatomic, strong) NSData *ivData;
@property (nonatomic, copy) NSString *mode;
@property (nonatomic, copy) NSString *padding;
@property (nonatomic, copy) NSString *outputFormat;

@end
