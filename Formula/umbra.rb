class Umbra < Formula
  desc "Generate guarded CLIs from KDL policy and committed API locks"
  homepage "https://github.com/coilyco/umbra"
  version "0.272.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.272.0/umbra-darwin-amd64"
      sha256 "e8715716c9413c80b2a16ed826bb29e6dc331fc831079d1c60e24180a30445d4"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.272.0/umbra-darwin-arm64"
      sha256 "68789e0c5d90db94a0841d6d54c48d0a204f25ce33dcc3ca6a7678e8f1309265"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.272.0/umbra-linux-amd64"
      sha256 "64af332907b8d086b997512f052b0c59f2a8664e2a476e739bc592ff324bd427"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.272.0/umbra-linux-arm64"
      sha256 "2b37b414b7d195fad0af715b1d68d36a1021d2977f758f9c18d8551a03eabc2a"
    end
  end

  def install
    bin.install Dir["umbra-*"].first => "umbra"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/umbra --version")
  end
end
