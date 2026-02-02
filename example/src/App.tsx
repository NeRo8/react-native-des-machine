import { useState, useMemo } from 'react';
import {
  StyleSheet,
  Text,
  TextInput,
  TouchableOpacity,
  ScrollView,
  Alert,
} from 'react-native';
import {
  DesMachine,
  Mode,
  Padding,
  Format,
  modeOptions,
  paddingOptions,
  formatOptions,
} from 'react-native-des-machine';
import type {
  ModeEncryptionType,
  OutputFormatType,
  PaddingEncryptionType,
} from 'react-native-des-machine';
import { DropDownField } from './widgets/DropDownField';

export default function App() {
  const [key, setKey] = useState('defaultKey');
  const [mode, setMode] = useState<ModeEncryptionType>(Mode.ECB);
  const [padding, setPadding] = useState<PaddingEncryptionType>(Padding.PKCS7);
  const [outputFormat, setOutputFormat] = useState<OutputFormatType>(
    Format.BASE64
  );

  const [plaintext, setPlaintext] = useState('Hello World!');
  const [encrypted, setEncrypted] = useState('');
  const [decrypted, setDecrypted] = useState('');

  // Create machine instance when params change
  const machine = useMemo(() => {
    if (key.length < 8) return null;
    try {
      return new DesMachine({ key, mode, padding, outputFormat });
    } catch {
      return null;
    }
  }, [key, mode, padding, outputFormat]);

  const handlePressEncrypt = () => {
    if (!machine) {
      Alert.alert('Error', 'Key must be at least 8 characters long');
      return;
    }
    try {
      const result = machine.encrypt(plaintext);
      setEncrypted(result);
      setDecrypted('');
    } catch (error) {
      Alert.alert('Error', `Failed to encrypt: ${error}`);
    }
  };

  const handlePressDecrypt = () => {
    if (!machine) {
      Alert.alert('Error', 'Key must be at least 8 characters long');
      return;
    }
    try {
      const result = machine.decrypt(encrypted);
      setDecrypted(result);
    } catch (error) {
      Alert.alert('Error', `Failed to decrypt: ${error}`);
    }
  };

  return (
    <ScrollView
      style={styles.scrollView}
      contentContainerStyle={styles.container}
    >
      <Text style={styles.title}>DES Machine</Text>

      {/* Key Input */}
      <Text style={styles.label}>Encryption Key (min 8 chars)</Text>
      <TextInput
        style={styles.input}
        placeholder="Enter encryption key"
        value={key}
        onChangeText={setKey}
      />
      {key.length > 0 && key.length < 8 && (
        <Text style={styles.errorText}>
          Key must be at least 8 characters ({key.length}/8)
        </Text>
      )}

      {/* Mode Dropdown */}
      <DropDownField
        label="Encryption Mode"
        options={modeOptions}
        value={mode}
        onValueChange={setMode}
      />

      {/* Padding Dropdown */}
      <DropDownField
        label="Padding"
        options={paddingOptions}
        value={padding}
        onValueChange={setPadding}
      />

      {/* Output Format Dropdown */}
      <DropDownField
        label="Output Format"
        options={formatOptions}
        value={outputFormat}
        onValueChange={setOutputFormat}
      />

      {/* Plaintext Input */}
      <Text style={styles.label}>Plaintext</Text>
      <TextInput
        style={[styles.input, styles.multilineInput]}
        placeholder="Enter text to encrypt"
        value={plaintext}
        onChangeText={setPlaintext}
        multiline
      />

      {/* Encrypt Button */}
      <TouchableOpacity
        style={[styles.button, !machine && styles.buttonDisabled]}
        onPress={handlePressEncrypt}
        disabled={!machine}
      >
        <Text style={styles.buttonText}>Encrypt</Text>
      </TouchableOpacity>

      {encrypted !== '' && (
        <>
          <Text style={styles.label}>Encrypted</Text>
          <Text style={styles.result} selectable>
            {encrypted}
          </Text>

          {/* Decrypt Button */}
          <TouchableOpacity
            style={[styles.button, styles.buttonSecondary]}
            onPress={handlePressDecrypt}
          >
            <Text style={styles.buttonText}>Decrypt</Text>
          </TouchableOpacity>

          {decrypted !== '' && (
            <>
              <Text style={styles.label}>Decrypted</Text>
              <Text style={styles.result}>{decrypted}</Text>
            </>
          )}
        </>
      )}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  scrollView: {
    flex: 1,
    backgroundColor: '#f5f5f5',
  },
  container: {
    flexGrow: 1,
    padding: 20,
    paddingTop: 60,
    paddingBottom: 40,
  },
  title: {
    fontSize: 28,
    fontWeight: 'bold',
    marginBottom: 24,
    textAlign: 'center',
    color: '#333',
  },
  label: {
    fontSize: 14,
    fontWeight: '600',
    marginTop: 16,
    marginBottom: 6,
    color: '#333',
  },
  input: {
    width: '100%',
    borderWidth: 1,
    borderColor: '#ccc',
    borderRadius: 8,
    padding: 14,
    backgroundColor: '#fff',
    fontSize: 16,
    marginBottom: 16,
  },
  multilineInput: {
    minHeight: 80,
    textAlignVertical: 'top',
  },
  button: {
    backgroundColor: '#007AFF',
    paddingHorizontal: 24,
    paddingVertical: 14,
    borderRadius: 8,
    marginTop: 8,
    marginBottom: 16,
    alignItems: 'center',
  },
  buttonSecondary: {
    backgroundColor: '#34C759',
  },
  buttonDisabled: {
    backgroundColor: '#ccc',
  },
  buttonText: {
    color: '#fff',
    fontSize: 16,
    fontWeight: '600',
  },
  result: {
    fontSize: 14,
    backgroundColor: '#e8e8e8',
    padding: 14,
    borderRadius: 8,
    width: '100%',
    marginTop: 4,
    marginBottom: 8,
    fontFamily: 'monospace',
  },
  errorText: {
    color: '#FF3B30',
    fontSize: 12,
    marginTop: -12,
    marginBottom: 8,
  },
});
