import { TurboModuleRegistry, type TurboModule } from 'react-native';

export type ModeEncryptionType = 'ECB' | 'CBC' | 'CFB' | 'OFB' | 'CTR';
export type PaddingEncryptionType = 'PKCS7' | 'ISO10126' | 'ZERO' | 'NONE';
export type OutputFormatType = 'BASE64' | 'HEX';

export interface DesMachineParams {
  key: string;
  mode?: ModeEncryptionType;
  padding?: PaddingEncryptionType;
  outputFormat?: OutputFormatType;
}

export interface Spec extends TurboModule {
  setMachineParams(params: DesMachineParams): void;
  encrypt(text: string): string;
  decrypt(text: string): string;
}

export default TurboModuleRegistry.getEnforcing<Spec>('DesMachine');
