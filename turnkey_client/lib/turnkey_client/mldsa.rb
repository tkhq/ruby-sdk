require 'openssl'
require 'base64'

module TurnkeyClient
  module MlDsa
    SEED_HEX_LENGTH = 64

    # Another ML-DSA parameter set is one entry here.
    PARAMS = {
      'API_KEY_CURVE_ML_DSA_44' => {
        openssl_name: 'ML-DSA-44',
        public_key_size: 1312,
        scheme: 'SIGNATURE_SCHEME_TK_API_ML_DSA_44',
      },
    }.freeze

    def self.supported?(algorithm)
      PARAMS.key?(algorithm)
    end

    def self.load(algorithm, private_key_hex)
      params = PARAMS.fetch(algorithm)
      seed = private_key_hex.to_s
      unless seed =~ /\A[0-9a-fA-F]{#{SEED_HEX_LENGTH}}\z/
        raise "Bad API key. Expected a 32-byte #{algorithm} private key, got #{seed.length / 2} bytes"
      end

      begin
        OpenSSL::PKey.generate_key(params[:openssl_name], hexseed: seed.downcase)
      rescue OpenSSL::PKey::PKeyError, ArgumentError => e
        raise "Unable to load an #{algorithm} key. This requires OpenSSL 3.5 or newer. #{e.message}"
      end
    end

    def self.public_key_bytes(algorithm, key)
      params = PARAMS.fetch(algorithm)
      raw = key.raw_public_key
      if raw.bytesize != params[:public_key_size]
        raise "Unable to read the #{algorithm} public key from OpenSSL"
      end
      raw
    end

    def self.public_key_hex(algorithm, key)
      public_key_bytes(algorithm, key).unpack('H*').first
    end

    def self.stamp_fields(algorithm, key, data)
      params = PARAMS.fetch(algorithm)
      signature = key.sign(nil, data)
      {
        public_key: OpenSSL::Digest::SHA256.hexdigest(public_key_bytes(algorithm, key)),
        scheme: params[:scheme],
        signature: Base64.urlsafe_encode64(signature, padding: false),
      }
    end
  end
end
