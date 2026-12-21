require 'openssl'

module TurnkeyClient
  module Ecdsa
    # Start of a raw P-256 private key in ASN.1 DER, so OpenSSL can load the hex scalar.
    ASN1_DER_P256_PRIVATE_KEY_PREFIX = "308141020100301306072a8648ce3d020106082a8648ce3d030107042730250201010420"
    SCHEME = 'SIGNATURE_SCHEME_TK_API_P256'

    def self.load(private_key_hex)
      pkcs8_hex = ASN1_DER_P256_PRIVATE_KEY_PREFIX + private_key_hex
      pkcs8_bytes = pkcs8_hex.scan(/../).map { |x| x.hex }.pack('c*')
      OpenSSL::PKey.read(pkcs8_bytes)
    end

    def self.public_key_hex(key)
      key.public_key.to_bn(:compressed).to_s(16).downcase
    end

    def self.stamp_fields(key, data)
      signature = key.dsa_sign_asn1(OpenSSL::Digest::SHA256.digest(data))
      {
        public_key: public_key_hex(key),
        scheme: SCHEME,
        signature: signature.unpack('H*').first,
      }
    end
  end
end
