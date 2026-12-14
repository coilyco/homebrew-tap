class Umbra < Formula
  desc "Generate guarded CLIs from KDL policy and committed API locks"
  homepage "https://github.com/coilyco/umbra"
  version "0.277.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.277.0/umbra-darwin-amd64"
      sha256 "e335fdb2b2a996b5604cf921cc1788d400df3f2dad7e44961262c0f682212221"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.277.0/umbra-darwin-arm64"
      sha256 "d102a86f69024346e57bdb2044071d80b6fcd3db95f03f08444c844a5f6de994"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.277.0/umbra-linux-amd64"
      sha256 "b1449e22b402d1a55e33184cc068ccf74d22ff4ba1b6dc8960c65a0111db0b09"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.277.0/umbra-linux-arm64"
      sha256 "4577ab27f19ccf038cdc06e1c92bcbf6fd7f6dbdeb94729617905435982ae5d6"
    end
  end

  def install
    bin.install Dir["umbra-*"].first => "umbra"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/umbra --version")
  end
end
