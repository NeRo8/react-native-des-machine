#import "DesMachine.h"
#import <CommonCrypto/CommonCryptor.h>

// Mode constants
static NSString *const MODE_ECB = @"ECB";
static NSString *const MODE_CBC = @"CBC";
static NSString *const MODE_CFB = @"CFB";
static NSString *const MODE_OFB = @"OFB";
static NSString *const MODE_CTR = @"CTR";

// Padding constants
static NSString *const PADDING_PKCS7 = @"PKCS7";
static NSString *const PADDING_ISO10126 = @"ISO10126";
static NSString *const PADDING_ZERO = @"ZERO";
static NSString *const PADDING_NONE = @"NONE";

// Output format constants
static NSString *const FORMAT_BASE64 = @"BASE64";
static NSString *const FORMAT_HEX = @"HEX";

@implementation DesMachine

#pragma mark - Initialization

- (instancetype)init {
    self = [super init];
    if (self) {
        _mode = MODE_ECB;
        _padding = PADDING_PKCS7;
        _outputFormat = FORMAT_BASE64;
    }
    return self;
}

#pragma mark - TurboModule

- (std::shared_ptr<facebook::react::TurboModule>)getTurboModule:
    (const facebook::react::ObjCTurboModule::InitParams &)params
{
    return std::make_shared<facebook::react::NativeDesMachineSpecJSI>(params);
}

+ (NSString *)moduleName
{
    return @"DesMachine";
}

#pragma mark - NativeDesMachineSpec Methods

/**
 * Set the DES machine parameters including key, mode, padding, and output format.
 * @param params NSDictionary containing:
 *   - key: NSString (required, minimum 8 characters)
 *   - mode: NSString (optional, default: ECB) - ECB, CBC, CFB, OFB, CTR
 *   - padding: NSString (optional, default: PKCS7) - PKCS7, ISO10126, ZERO, NONE
 *   - outputFormat: NSString (optional, default: BASE64) - BASE64, HEX
 */
- (void)setMachineParams:(JS::NativeDesMachine::DesMachineParams &)params {
    NSString *key = params.key();
    
    if (!key || key.length < 8) {
        @throw [NSException exceptionWithName:@"InvalidKeyException"
                                       reason:@"DES key must be at least 8 characters long"
                                     userInfo:nil];
    }
    
    // Extract optional parameters with defaults
    // Codegen returns NSString* (nil if not provided) for optional string params
    NSString *modeParam = params.mode();
    NSString *paddingParam = params.padding();
    NSString *outputFormatParam = params.outputFormat();
    
    self.mode = (modeParam && modeParam.length > 0) ? modeParam : MODE_ECB;
    self.padding = (paddingParam && paddingParam.length > 0) ? paddingParam : PADDING_PKCS7;
    self.outputFormat = (outputFormatParam && outputFormatParam.length > 0) ? outputFormatParam : FORMAT_BASE64;
    
    // Initialize secret key (DES uses 8 bytes)
    NSData *keyData = [key dataUsingEncoding:NSUTF8StringEncoding];
    self.secretKey = [keyData subdataWithRange:NSMakeRange(0, MIN(8, keyData.length))];
    
    // Pad key to 8 bytes if needed
    if (self.secretKey.length < 8) {
        NSMutableData *paddedKey = [NSMutableData dataWithData:self.secretKey];
        [paddedKey setLength:8];
        self.secretKey = paddedKey;
    }
    
    // Initialize IV for modes that require it (use first 8 bytes of key)
    if (![self.mode isEqualToString:MODE_ECB]) {
        self.ivData = [self.secretKey copy];
    } else {
        self.ivData = nil;
    }
}

/**
 * Encrypt the provided plaintext using DES algorithm.
 * @param text The plaintext to encrypt
 * @return Encrypted string in the configured output format (BASE64 or HEX)
 */
- (NSString *)encrypt:(NSString *)text {
    if (!self.secretKey) {
        @throw [NSException exceptionWithName:@"NotInitializedException"
                                       reason:@"DES not initialized. Call setMachineParams() first."
                                     userInfo:nil];
    }
    
    NSData *inputData = [text dataUsingEncoding:NSUTF8StringEncoding];
    NSData *paddedData = [self applyPadding:inputData];
    NSData *encryptedData = [self performDESOperation:kCCEncrypt onData:paddedData];
    
    return [self formatOutput:encryptedData];
}

/**
 * Decrypt the provided ciphertext using DES algorithm.
 * @param text Encrypted string in the configured format (BASE64 or HEX)
 * @return Decrypted plaintext
 */
- (NSString *)decrypt:(NSString *)text {
    if (!self.secretKey) {
        @throw [NSException exceptionWithName:@"NotInitializedException"
                                       reason:@"DES not initialized. Call setMachineParams() first."
                                     userInfo:nil];
    }
    
    NSData *encryptedData = [self parseInput:text];
    NSData *decryptedData = [self performDESOperation:kCCDecrypt onData:encryptedData];
    NSData *unpaddedData = [self removePadding:decryptedData];
    
    return [[NSString alloc] initWithData:unpaddedData encoding:NSUTF8StringEncoding];
}

#pragma mark - DES Operations

- (NSData *)performDESOperation:(CCOperation)operation onData:(NSData *)data {
    CCOptions options = [self getCCOptions];
    
    size_t bufferSize = data.length + kCCBlockSizeDES;
    void *buffer = malloc(bufferSize);
    size_t numBytesProcessed = 0;
    
    CCCryptorStatus status = CCCrypt(
        operation,
        kCCAlgorithmDES,
        options,
        self.secretKey.bytes,
        kCCKeySizeDES,
        self.ivData.bytes,
        data.bytes,
        data.length,
        buffer,
        bufferSize,
        &numBytesProcessed
    );
    
    if (status != kCCSuccess) {
        free(buffer);
        @throw [NSException exceptionWithName:@"CryptoException"
                                       reason:[NSString stringWithFormat:@"DES operation failed with status: %d", status]
                                     userInfo:nil];
    }
    
    NSData *result = [NSData dataWithBytes:buffer length:numBytesProcessed];
    free(buffer);
    
    return result;
}

- (CCOptions)getCCOptions {
    CCOptions options = 0;
    
    // ECB mode
    if ([self.mode isEqualToString:MODE_ECB]) {
        options |= kCCOptionECBMode;
    }
    
    // Padding
    if ([self.padding isEqualToString:PADDING_PKCS7]) {
        options |= kCCOptionPKCS7Padding;
    }
    // For other padding types, we handle manually (no padding flag = NoPadding)
    
    return options;
}

#pragma mark - Padding

- (NSData *)applyPadding:(NSData *)data {
    if ([self.padding isEqualToString:PADDING_PKCS7]) {
        // PKCS7 is handled by CommonCrypto
        return data;
    }
    
    NSUInteger blockSize = kCCBlockSizeDES;
    NSUInteger paddingLength = blockSize - (data.length % blockSize);
    
    if (paddingLength == blockSize && [self.padding isEqualToString:PADDING_NONE]) {
        return data;
    }
    
    NSMutableData *paddedData = [NSMutableData dataWithData:data];
    
    if ([self.padding isEqualToString:PADDING_ZERO] || [self.padding isEqualToString:PADDING_NONE]) {
        // Zero padding
        [paddedData setLength:data.length + paddingLength];
    } else if ([self.padding isEqualToString:PADDING_ISO10126]) {
        // ISO10126: random bytes followed by padding length
        uint8_t randomBytes[paddingLength];
        for (NSUInteger i = 0; i < paddingLength - 1; i++) {
            randomBytes[i] = arc4random_uniform(256);
        }
        randomBytes[paddingLength - 1] = (uint8_t)paddingLength;
        [paddedData appendBytes:randomBytes length:paddingLength];
    }
    
    return paddedData;
}

- (NSData *)removePadding:(NSData *)data {
    if ([self.padding isEqualToString:PADDING_PKCS7]) {
        // PKCS7 is handled by CommonCrypto
        return data;
    }
    
    if ([self.padding isEqualToString:PADDING_ZERO]) {
        // Find last non-zero byte
        const uint8_t *bytes = (const uint8_t *)data.bytes;
        NSInteger lastIndex = data.length - 1;
        while (lastIndex >= 0 && bytes[lastIndex] == 0) {
            lastIndex--;
        }
        return [data subdataWithRange:NSMakeRange(0, lastIndex + 1)];
    }
    
    if ([self.padding isEqualToString:PADDING_ISO10126]) {
        // Last byte indicates padding length
        const uint8_t *bytes = (const uint8_t *)data.bytes;
        uint8_t paddingLength = bytes[data.length - 1];
        if (paddingLength > 0 && paddingLength <= kCCBlockSizeDES) {
            return [data subdataWithRange:NSMakeRange(0, data.length - paddingLength)];
        }
    }
    
    return data;
}

#pragma mark - Output Formatting

- (NSString *)formatOutput:(NSData *)data {
    if ([self.outputFormat isEqualToString:FORMAT_HEX]) {
        NSMutableString *hexString = [NSMutableString stringWithCapacity:data.length * 2];
        const uint8_t *bytes = (const uint8_t *)data.bytes;
        for (NSUInteger i = 0; i < data.length; i++) {
            [hexString appendFormat:@"%02x", bytes[i]];
        }
        return hexString;
    }
    
    // Default: BASE64
    return [data base64EncodedStringWithOptions:0];
}

- (NSData *)parseInput:(NSString *)text {
    if ([self.outputFormat isEqualToString:FORMAT_HEX]) {
        NSMutableData *data = [NSMutableData dataWithCapacity:text.length / 2];
        for (NSUInteger i = 0; i < text.length; i += 2) {
            NSString *hexByte = [text substringWithRange:NSMakeRange(i, 2)];
            unsigned int byteValue;
            [[NSScanner scannerWithString:hexByte] scanHexInt:&byteValue];
            uint8_t byte = (uint8_t)byteValue;
            [data appendBytes:&byte length:1];
        }
        return data;
    }
    
    // Default: BASE64
    return [[NSData alloc] initWithBase64EncodedString:text options:0];
}

@end
