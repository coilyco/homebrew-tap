class Umbra < Formula
  desc "Generate guarded CLIs from KDL policy and committed API locks"
  homepage "https://github.com/coilyco/umbra"
  version "0.275.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.275.0/umbra-darwin-amd64"
      sha256 "1dbe761c4e768e071a0eca4d6eec7d46daf422a2798718e9d44d801c293cbd41"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.275.0/umbra-darwin-arm64"
      sha256 "d21befe0bf2c130a900693df2f18b1bddf4eb49e04e8c4462dec1af7bbcd696e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.275.0/umbra-linux-amd64"
      sha256 "4d84f92dd5c97e6e32349f757f1441446b7ab5530a1d8b2fac557eca81434126"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.275.0/umbra-linux-arm64"
      sha256 "cb8294e6502afa014e2e02b412023654506486602acc39b0575108a4fbf5d3d9"
    end
  end

  def install
    bin.install Dir["umbra-*"].first => "umbra"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/umbra --version")
  end
end
