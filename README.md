# react-native-des-machine

A React Native TurboModule that provides DES (Data Encryption Standard) encryption and decryption with support for multiple cipher modes, padding schemes, and output formats.

## Features

- DES encryption and decryption
- Multiple cipher modes: ECB, CBC, CFB, OFB, CTR
- Multiple padding schemes: PKCS7, ISO10126, Zero, None
- Output formats: Base64, Hexadecimal
- Native implementation for both iOS and Android
- TurboModule support for improved performance

## Installation

Using npm:

```sh
npm install react-native-des-machine
```

Using yarn:

```sh
yarn add react-native-des-machine
```

### iOS Setup

After installing, run pod install:

```sh
cd ios && pod install
```

### Android Setup

No additional setup required. The library auto-links on Android.

## Usage

### Basic Example

```typescript
import {
  setMachineParams,
  encrypt,
  decrypt,
  Mode,
  Padding,
  Format,
} from 'react-native-des-machine';

// Initialize the DES machine with your encryption key
setMachineParams({
  key: 'mySecretKey123', // minimum 8 characters
});

// Encrypt text
const encrypted = encrypt('Hello World!');
console.log('Encrypted:', encrypted);
// Output: "Encrypted: 2jmj7l5rSw0yVb/vlWAYkK/YBwk="

// Decrypt text
const decrypted = decrypt(encrypted);
console.log('Decrypted:', decrypted);
// Output: "Decrypted: Hello World!"
```

### Advanced Configuration

```typescript
import {
  setMachineParams,
  encrypt,
  decrypt,
  Mode,
  Padding,
  Format,
} from 'react-native-des-machine';

// Configure with custom mode, padding, and output format
setMachineParams({
  key: 'mySecretKey123',
  mode: Mode.CBC, // Cipher Block Chaining mode
  padding: Padding.PKCS7, // PKCS7 padding
  outputFormat: Format.HEX, // Hexadecimal output
});

const encrypted = encrypt('Sensitive data');
console.log('Encrypted (hex):', encrypted);
// Output: "Encrypted (hex): 4a6f686e446f65..."

const decrypted = decrypt(encrypted);
console.log('Decrypted:', decrypted);
```

## API Reference

### `setMachineParams(params: DesMachineParams): void`

Initialize the DES machine with encryption parameters.

#### Parameters

| Parameter      | Type                    | Required | Default    | Description                           |
| -------------- | ----------------------- | -------- | ---------- | ------------------------------------- |
| `key`          | `string`                | Yes      | -          | Encryption key (minimum 8 characters) |
| `mode`         | `ModeEncryptionType`    | No       | `'ECB'`    | Cipher mode                           |
| `padding`      | `PaddingEncryptionType` | No       | `'PKCS7'`  | Padding scheme                        |
| `outputFormat` | `OutputFormatType`      | No       | `'BASE64'` | Output encoding format                |

### `encrypt(text: string): string`

Encrypt plaintext using the configured DES parameters.

- **Parameters:** `text` - The plaintext string to encrypt
- **Returns:** Encrypted string in the configured output format
- **Throws:** Error if `setMachineParams()` has not been called

### `decrypt(text: string): string`

Decrypt ciphertext using the configured DES parameters.

- **Parameters:** `text` - The encrypted string to decrypt
- **Returns:** Decrypted plaintext string
- **Throws:** Error if `setMachineParams()` has not been called

## Constants

### Mode

| Constant   | Value   | Description                   |
| ---------- | ------- | ----------------------------- |
| `Mode.ECB` | `'ECB'` | Electronic Codebook (default) |
| `Mode.CBC` | `'CBC'` | Cipher Block Chaining         |
| `Mode.CFB` | `'CFB'` | Cipher Feedback               |
| `Mode.OFB` | `'OFB'` | Output Feedback               |
| `Mode.CTR` | `'CTR'` | Counter                       |

### Padding

| Constant           | Value        | Description              |
| ------------------ | ------------ | ------------------------ |
| `Padding.PKCS7`    | `'PKCS7'`    | PKCS#7 padding (default) |
| `Padding.ISO10126` | `'ISO10126'` | ISO 10126 padding        |
| `Padding.ZERO`     | `'ZERO'`     | Zero padding             |
| `Padding.NONE`     | `'NONE'`     | No padding               |

### Format

| Constant        | Value      | Description               |
| --------------- | ---------- | ------------------------- |
| `Format.BASE64` | `'BASE64'` | Base64 encoding (default) |
| `Format.HEX`    | `'HEX'`    | Hexadecimal encoding      |

## TypeScript Support

The library includes full TypeScript definitions:

```typescript
import type {
  DesMachineParams,
  ModeEncryptionType,
  PaddingEncryptionType,
  OutputFormatType,
} from 'react-native-des-machine';
```

## Security Notice

DES is considered cryptographically weak by modern standards due to its 56-bit key size. For production applications requiring strong encryption, consider using AES or other modern algorithms. This library is suitable for:

- Legacy system compatibility
- Educational purposes
- Low-security applications

## Contributing

- [Development workflow](CONTRIBUTING.md#development-workflow)
- [Sending a pull request](CONTRIBUTING.md#sending-a-pull-request)
- [Code of conduct](CODE_OF_CONDUCT.md)

## License

MIT

---

Made with [create-react-native-library](https://github.com/callstack/react-native-builder-bob)
