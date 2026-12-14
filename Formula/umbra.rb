class Umbra < Formula
  desc "Generate guarded CLIs from KDL policy and committed API locks"
  homepage "https://github.com/coilyco/umbra"
  version "0.276.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.276.0/umbra-darwin-amd64"
      sha256 "9afe0a76f79d0c32a4f6e5693fdf1be9c465653bc3f8515de550c90afe79fc2a"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.276.0/umbra-darwin-arm64"
      sha256 "4443d70dcc773c78bcb4fc2d585098d2c49dc9a69c249d8702d6e7f454c8ae29"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.276.0/umbra-linux-amd64"
      sha256 "bdc093b79beba437e3c859d83db777bbcd40383ee02afc3d65eef7be92d28589"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.276.0/umbra-linux-arm64"
      sha256 "baf077488aa42f921909c30c6a0ab195f4fb75b839d68981eaad9357e8632c5f"
    end
  end

  def install
    bin.install Dir["umbra-*"].first => "umbra"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/umbra --version")
  end
end
