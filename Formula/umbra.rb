class Umbra < Formula
  desc "Generate guarded CLIs from KDL policy and committed API locks"
  homepage "https://github.com/coilyco/umbra"
  version "0.271.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.271.0/umbra-darwin-amd64"
      sha256 "6860a873894e6545969ff2aa6f30bc6b7fae5230b3051d4f00ced22bd2bd5ae8"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.271.0/umbra-darwin-arm64"
      sha256 "1a1dd19e44c7d72cbe54dd794b63d351d0518cab00ceb201e5e1d9f474b888f1"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.271.0/umbra-linux-amd64"
      sha256 "098d0917de5802b3a60a8ee9608df8758ddde22721567e25166a209d174e4a7c"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.271.0/umbra-linux-arm64"
      sha256 "17503ffc3b4db9580e85b4699eedade6d12eb9648d391978bea398bc729a7fda"
    end
  end

  def install
    bin.install Dir["umbra-*"].first => "umbra"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/umbra --version")
  end
end
