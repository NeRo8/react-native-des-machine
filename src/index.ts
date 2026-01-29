import DesMachine, { type DesMachineParams } from './NativeDesMachine';
import type {
  ModeEncryptionType,
  PaddingEncryptionType,
  OutputFormatType,
} from './NativeDesMachine';

const Padding: Record<PaddingEncryptionType, PaddingEncryptionType> = {
  PKCS7: 'PKCS7',
  ISO10126: 'ISO10126',
  ZERO: 'ZERO',
  NONE: 'NONE',
};

const Mode: Record<ModeEncryptionType, ModeEncryptionType> = {
  ECB: 'ECB',
  CBC: 'CBC',
  CFB: 'CFB',
  OFB: 'OFB',
  CTR: 'CTR',
};

const Format: Record<OutputFormatType, OutputFormatType> = {
  BASE64: 'BASE64',
  HEX: 'HEX',
};

interface OptionsList<T extends string> {
  label: string;
  value: T;
}

const modeOptions: OptionsList<ModeEncryptionType>[] = [
  { label: 'ECB (Electronic Codebook)', value: Mode.ECB },
  { label: 'CBC (Cipher Block Chaining)', value: Mode.CBC },
  { label: 'CFB (Cipher Feedback)', value: Mode.CFB },
  { label: 'OFB (Output Feedback)', value: Mode.OFB },
  { label: 'CTR (Counter)', value: Mode.CTR },
];

const paddingOptions: OptionsList<PaddingEncryptionType>[] = [
  { label: 'PKCS7', value: Padding.PKCS7 },
  { label: 'ISO10126', value: Padding.ISO10126 },
  { label: 'Zero Padding', value: Padding.ZERO },
  { label: 'No Padding', value: Padding.NONE },
];

const formatOptions: OptionsList<OutputFormatType>[] = [
  { label: 'Base64', value: Format.BASE64 },
  { label: 'Hexadecimal', value: Format.HEX },
];

const defaultParams: Partial<DesMachineParams> = {
  mode: Mode.ECB,
  padding: Padding.PKCS7,
  outputFormat: Format.BASE64,
};

export function setMachineParams(params: DesMachineParams): void {
  DesMachine.setMachineParams({
    ...defaultParams,
    ...params,
  });
}

export function encrypt(text: string): string {
  return DesMachine.encrypt(text);
}

export function decrypt(text: string): string {
  return DesMachine.decrypt(text);
}

export { Mode, Padding, Format, modeOptions, paddingOptions, formatOptions };
export type { ModeEncryptionType, PaddingEncryptionType, OutputFormatType };
