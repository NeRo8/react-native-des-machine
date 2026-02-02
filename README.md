# react-native-des-machine

[![npm version](https://img.shields.io/npm/v/react-native-des-machine.svg)](https://www.npmjs.com/package/react-native-des-machine)
[![npm downloads](https://img.shields.io/npm/dm/react-native-des-machine.svg)](https://www.npmjs.com/package/react-native-des-machine)
[![license](https://img.shields.io/npm/l/react-native-des-machine.svg)](https://github.com/NeRo8/react-native-des-machine/blob/main/LICENSE)
[![platform](https://img.shields.io/badge/platform-iOS%20%7C%20Android-lightgrey.svg)](https://reactnative.dev/)

A React Native TurboModule that provides DES (Data Encryption Standard) encryption and decryption with support for multiple cipher modes, padding schemes, and output formats.

## Features

- DES encryption and decryption
- Multiple cipher modes: ECB, CBC, CFB, OFB, CTR
- Multiple padding schemes: PKCS7, ISO10126, Zero, None
- Output formats: Base64, Hexadecimal
- Native implementation for both iOS and Android
- TurboModule support for improved performance
- Pre-built options arrays for easy UI integration
- Full TypeScript support

## Compatibility

| Platform     | Minimum Version |
| ------------ | --------------- |
| iOS          | 13.0+           |
| Android      | API 21+ (5.0)   |
| React Native | 0.71+           |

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
import { setMachineParams, encrypt, decrypt } from 'react-native-des-machine';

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

### Using Pre-built Options for UI

The library exports pre-built option arrays that can be used directly with dropdown/picker components:

```typescript
import {
  modeOptions,
  paddingOptions,
  formatOptions,
} from 'react-native-des-machine';

// modeOptions structure:
// [
//   { label: 'ECB (Electronic Codebook)', value: 'ECB' },
//   { label: 'CBC (Cipher Block Chaining)', value: 'CBC' },
//   { label: 'CFB (Cipher Feedback)', value: 'CFB' },
//   { label: 'OFB (Output Feedback)', value: 'OFB' },
//   { label: 'CTR (Counter)', value: 'CTR' },
// ]

// Use with React Native Picker or any dropdown component
<Picker selectedValue={selectedMode} onValueChange={setSelectedMode}>
  {modeOptions.map((option) => (
    <Picker.Item key={option.value} label={option.label} value={option.value} />
  ))}
</Picker>;
```

## API Reference

### Functions

#### `setMachineParams(params: DesMachineParams): void`

Initialize the DES machine with encryption parameters. Must be called before `encrypt()` or `decrypt()`.

| Parameter      | Type                    | Required | Default    | Description                           |
| -------------- | ----------------------- | -------- | ---------- | ------------------------------------- |
| `key`          | `string`                | Yes      | -          | Encryption key (minimum 8 characters) |
| `mode`         | `ModeEncryptionType`    | No       | `'ECB'`    | Cipher mode                           |
| `padding`      | `PaddingEncryptionType` | No       | `'PKCS7'`  | Padding scheme                        |
| `outputFormat` | `OutputFormatType`      | No       | `'BASE64'` | Output encoding format                |

#### `encrypt(text: string): string`

Encrypt plaintext using the configured DES parameters.

- **Parameters:** `text` - The plaintext string to encrypt
- **Returns:** Encrypted string in the configured output format
- **Throws:** Error if `setMachineParams()` has not been called

#### `decrypt(text: string): string`

Decrypt ciphertext using the configured DES parameters.

- **Parameters:** `text` - The encrypted string to decrypt
- **Returns:** Decrypted plaintext string
- **Throws:** Error if `setMachineParams()` has not been called

### Constants

#### Mode

| Constant   | Value   | Description                   |
| ---------- | ------- | ----------------------------- |
| `Mode.ECB` | `'ECB'` | Electronic Codebook (default) |
| `Mode.CBC` | `'CBC'` | Cipher Block Chaining         |
| `Mode.CFB` | `'CFB'` | Cipher Feedback               |
| `Mode.OFB` | `'OFB'` | Output Feedback               |
| `Mode.CTR` | `'CTR'` | Counter                       |

#### Padding

| Constant           | Value        | Description              |
| ------------------ | ------------ | ------------------------ |
| `Padding.PKCS7`    | `'PKCS7'`    | PKCS#7 padding (default) |
| `Padding.ISO10126` | `'ISO10126'` | ISO 10126 padding        |
| `Padding.ZERO`     | `'ZERO'`     | Zero padding             |
| `Padding.NONE`     | `'NONE'`     | No padding               |

#### Format

| Constant        | Value      | Description               |
| --------------- | ---------- | ------------------------- |
| `Format.BASE64` | `'BASE64'` | Base64 encoding (default) |
| `Format.HEX`    | `'HEX'`    | Hexadecimal encoding      |

### Pre-built Options Arrays

These arrays are useful for building UI components like dropdowns or pickers:

| Export           | Type                                   | Description                 |
| ---------------- | -------------------------------------- | --------------------------- |
| `modeOptions`    | `OptionsList<ModeEncryptionType>[]`    | Mode options with labels    |
| `paddingOptions` | `OptionsList<PaddingEncryptionType>[]` | Padding options with labels |
| `formatOptions`  | `OptionsList<OutputFormatType>[]`      | Format options with labels  |

Each option has the structure: `{ label: string, value: string }`

## TypeScript Support

The library includes full TypeScript definitions:

```typescript
import {
  // Functions
  setMachineParams,
  encrypt,
  decrypt,
  // Constants
  Mode,
  Padding,
  Format,
  // Pre-built options
  modeOptions,
  paddingOptions,
  formatOptions,
} from 'react-native-des-machine';

// Types
import type {
  DesMachineParams,
  ModeEncryptionType,
  PaddingEncryptionType,
  OutputFormatType,
} from 'react-native-des-machine';
```

## Complete Exports

| Export                  | Type     | Description                      |
| ----------------------- | -------- | -------------------------------- |
| `setMachineParams`      | Function | Initialize DES with parameters   |
| `encrypt`               | Function | Encrypt plaintext                |
| `decrypt`               | Function | Decrypt ciphertext               |
| `Mode`                  | Constant | Cipher mode constants            |
| `Padding`               | Constant | Padding scheme constants         |
| `Format`                | Constant | Output format constants          |
| `modeOptions`           | Array    | Pre-built mode options for UI    |
| `paddingOptions`        | Array    | Pre-built padding options for UI |
| `formatOptions`         | Array    | Pre-built format options for UI  |
| `ModeEncryptionType`    | Type     | TypeScript type for modes        |
| `PaddingEncryptionType` | Type     | TypeScript type for padding      |
| `OutputFormatType`      | Type     | TypeScript type for formats      |

## Security Notice

DES is considered cryptographically weak by modern standards due to its 56-bit key size. For production applications requiring strong encryption, consider using AES or other modern algorithms. This library is suitable for:

- Legacy system compatibility
- Educational purposes
- Low-security applications

## Contributing

- [Development workflow](CONTRIBUTING.md#development-workflow)
- [Sending a pull request](CONTRIBUTING.md#sending-a-pull-request)
- [Code of conduct](CODE_OF_CONDUCT.md)

## Support

If you find this library helpful, please consider giving it a star on GitHub!

- [Report a bug](https://github.com/NeRo8/react-native-des-machine/issues)
- [Request a feature](https://github.com/NeRo8/react-native-des-machine/issues)

## License

MIT

---

Made with [create-react-native-library](https://github.com/callstack/react-native-builder-bob)
