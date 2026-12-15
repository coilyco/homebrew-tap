class Umbra < Formula
  desc "Generate guarded CLIs from KDL policy and committed API locks"
  homepage "https://github.com/coilyco/umbra"
  version "0.281.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.281.0/umbra-darwin-amd64"
      sha256 "b07f9635a5f4acaf8e7661f7d1ceb1758c6e7e2808144773329bcad611fc0453"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.281.0/umbra-darwin-arm64"
      sha256 "f7e2bf77a96417ed9f551e7173091bf6bb8bb08f26a7c298f69788f37423c376"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.281.0/umbra-linux-amd64"
      sha256 "11ffe0b6d1879db6db9b965a0a4cfd37b58220913d53a75ebf70141267473893"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.281.0/umbra-linux-arm64"
      sha256 "9752ebd1cff331a318d45580638a91c72ac29120d483bba0460047b9fe02a95d"
    end
  end

  def install
    bin.install Dir["umbra-*"].first => "umbra"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/umbra --version")
  end
end
