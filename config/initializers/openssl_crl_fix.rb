# require 'openssl'

# # Modify the default SSL context to disable CRL checking
# OpenSSL::SSL::SSLContext::DEFAULT_PARAMS[:verify_flags] = OpenSSL::X509::V_FLAG_CRL_CHECK_ALL ^ OpenSSL::X509::V_FLAG_CRL_CHECK

# require 'openssl'

# # Patch the default SSL context to disable CRL checking (OpenSSL 3.x safe)
# module DisableCRLChecks
#   def set_params(params = {})
#     super
#     if verify_mode == OpenSSL::SSL::VERIFY_PEER
#       # Disable CRL checks by adjusting the internal X509 store flags
#       store = OpenSSL::X509::Store.new
#       store.set_default_paths
#       # Remove CRL check flags (both partial and full)
#       store.flags = store.flags & ~OpenSSL::X509::V_FLAG_CRL_CHECK & ~OpenSSL::X509::V_FLAG_CRL_CHECK_ALL
#       self.cert_store = store
#     end
#     self
#   end
# end

# OpenSSL::SSL::SSLContext.prepend(DisableCRLChecks)

require 'openssl'

module DisableCRLChecks
  def set_params(params = {})
    super

    # Build a custom X509 store without CRL checking flags
    store = OpenSSL::X509::Store.new
    store.set_default_paths

    # Assign it as the certificate store
    self.cert_store = store

    self
  end
end

OpenSSL::SSL::SSLContext.prepend(DisableCRLChecks)