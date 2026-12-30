class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1185.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1185.0/aos-darwin-arm64"
    sha256 "3b9c3a2a90a061a31eda208c3cfbb375130ae11a59e90314004cf4ba1081a3cd"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1185.0/aoscompose-darwin-arm64"
      sha256 "3b9c3a2a90a061a31eda208c3cfbb375130ae11a59e90314004cf4ba1081a3cd"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1185.0/aosguard-darwin-arm64"
      sha256 "eeaa55e61d22c0cb09aee36378974d445ea3a8d378e1654701c6151290a6c04e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1185.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e4ad585bed975bc167932674bb1a8ee7f17aa75459a348c65f54f44630683c62"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1185.0/aos-linux-amd64"
      sha256 "8ce397ac7316d698dfc7c68632b61621b79bf0825f821ced265dad0da60d963c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1185.0/aoscompose-linux-amd64"
        sha256 "8ce397ac7316d698dfc7c68632b61621b79bf0825f821ced265dad0da60d963c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1185.0/aosguard-linux-amd64"
        sha256 "2cb2c159fc609c7a742a40f0027ece229e0a3506fdc1bb2641882010b2fdc1a0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1185.0/treehouse-linux-amd64"
        sha256 "66eb0396ebee601d0523a705911392552ef4fc7417777882981ecc4c3bdfb78f"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1185.0/aos-linux-arm64"
      sha256 "700efb41b3f3d2c4169a7727094ea906c169dfa28fde03903d57a348dd84f43f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1185.0/aoscompose-linux-arm64"
        sha256 "700efb41b3f3d2c4169a7727094ea906c169dfa28fde03903d57a348dd84f43f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1185.0/aosguard-linux-arm64"
        sha256 "aecc734d85388b9a65f078fecbf11a650a2f1acfff1c5441d241546723963470"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1185.0/treehouse-linux-arm64"
        sha256 "94de724709c14003f7d5b49d6984b63f4dd77c50fad3514c8c3314e1d4241b32"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/treehouse to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("treehouse").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/treehouse"
    else
      resource("treehouse").stage { bin.install Dir["treehouse-*"].first => "treehouse" }
    end
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
