class Umbra < Formula
  desc "Generate guarded CLIs from KDL policy and committed API locks"
  homepage "https://github.com/coilyco/umbra"
  version "0.279.0"
  license "MIT"

  on_macos do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.279.0/umbra-darwin-amd64"
      sha256 "5c5a90da599a2f5f45473d820b309aaaeb1b609a4e4c02eda78fd7351eb2e584"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.279.0/umbra-darwin-arm64"
      sha256 "08c21a23ff90a145d9d6f9fde875a370325f9fc59cc0fde92549ce3649640bca"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/umbra/releases/download/v0.279.0/umbra-linux-amd64"
      sha256 "42358f389f20d706ce825a6ea742cb7fa8f925a150587e4df7ff56e5b0424bad"
    end
    on_arm do
      url "https://github.com/coilyco/umbra/releases/download/v0.279.0/umbra-linux-arm64"
      sha256 "22e88e6816192f9503037d7366968a7cd8aa48ca7688a97d9a2cd9e521de4181"
    end
  end

  def install
    bin.install Dir["umbra-*"].first => "umbra"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/umbra --version")
  end
end
