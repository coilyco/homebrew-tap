class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1127.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1127.0/aos-darwin-arm64"
    sha256 "dfc20f9ff5870baf2f370b10ad81d5100cfb73bcc31f36166ea722c4a65f51d8"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1127.0/aoscompose-darwin-arm64"
      sha256 "dfc20f9ff5870baf2f370b10ad81d5100cfb73bcc31f36166ea722c4a65f51d8"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1127.0/aosguard-darwin-arm64"
      sha256 "d533b9059e8db25be56bbd3dc0610434a46f1f6e9c13b84346c01ddcf10481f4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1127.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "bf7fd54ba3862a631b3dec67734f25f2b390b927e41be2bf0deaed41d6185526"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1127.0/aos-linux-amd64"
      sha256 "3d1d3c1cde2589d5b885ad005ca7ec670dad7ea6f36dc8203da97446224e2a0f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1127.0/aoscompose-linux-amd64"
        sha256 "3d1d3c1cde2589d5b885ad005ca7ec670dad7ea6f36dc8203da97446224e2a0f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1127.0/aosguard-linux-amd64"
        sha256 "c142ba47307a1f8bfa05d73f32d582f212f0c71fb231706ab832bee6ea7250c4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1127.0/treehouse-linux-amd64"
        sha256 "9392e23aa1019a27ce163f5f63eca3c8ca4d1be498fbec10eaeb26de68249e76"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1127.0/aos-linux-arm64"
      sha256 "c9786e6ccef9cfc53f721894fbae37348e1a35c381090b65cb899b45b13772bc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1127.0/aoscompose-linux-arm64"
        sha256 "c9786e6ccef9cfc53f721894fbae37348e1a35c381090b65cb899b45b13772bc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1127.0/aosguard-linux-arm64"
        sha256 "d3ca90fa4a358b5c76cede41c3608a2ec4ac941a9c3cae1f2dc80034e31e7928"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1127.0/treehouse-linux-arm64"
        sha256 "6df45915f422ccce5449ab04a0d0ca804478b03737184b4b104cd22392f23c3b"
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
