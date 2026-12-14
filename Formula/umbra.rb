class Umbra < Formula
  desc "Generate guarded CLIs from KDL policy and committed API locks"
  homepage "https://github.com/coilyco/umbra"
  version "0.274.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.274.0/umbra-darwin-amd64"
      sha256 "d6856378d7878a9b1e0ac7279054b8fe963e2775b8924566bf3a59495dddd38e"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.274.0/umbra-darwin-arm64"
      sha256 "35a78be014be45b4f36e47919b315e14e16e87b437d0e76ceee7778800133701"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.274.0/umbra-linux-amd64"
      sha256 "57f64c58cfe3329e35e02ebadbf80beae67619054789d3592ab086380ab5b17d"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.274.0/umbra-linux-arm64"
      sha256 "01cb13f8e4de112355edeb3f601a6c55de2b84cba7304e05fc174d0cc17d757d"
    end
  end

  def install
    bin.install Dir["umbra-*"].first => "umbra"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/umbra --version")
  end
end
