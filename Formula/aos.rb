class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.836.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.836.0/aos-darwin-arm64"
    sha256 "ae94f583fda585d09887b0d4486f47c8691b729e56a9f5395c9db490f72fe705"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.836.0/aoscompose-darwin-arm64"
      sha256 "ae94f583fda585d09887b0d4486f47c8691b729e56a9f5395c9db490f72fe705"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.836.0/aosguard-darwin-arm64"
      sha256 "4e065cb9b88bbd0819f863d35a333aae3eba63bf7a6677646792be6c63cb1d52"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.836.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d5493136e4aef4df6a6bb95b8c1f842df66d88ccac00da5dddb48cfbeb511b52"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.836.0/aos-linux-amd64"
      sha256 "3ec3002e5e48544b8e2e96e01325cc5d1641949327ec66f8f2e16ca6b0c71343"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.836.0/aoscompose-linux-amd64"
        sha256 "3ec3002e5e48544b8e2e96e01325cc5d1641949327ec66f8f2e16ca6b0c71343"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.836.0/aosguard-linux-amd64"
        sha256 "b993a903b336f8d766fd3f431a4f9057ee7dbb0fd08247d8126b54efbf295cbb"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.836.0/treehouse-linux-amd64"
        sha256 "017a5a3d6e81959d357c67650282eabba4938ac6149468b526bf5b7ebbe12008"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.836.0/aos-linux-arm64"
      sha256 "4cf1571f85b44a52141eb1b651eea28c7fbcceac70f723564c7725aa3528a03e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.836.0/aoscompose-linux-arm64"
        sha256 "4cf1571f85b44a52141eb1b651eea28c7fbcceac70f723564c7725aa3528a03e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.836.0/aosguard-linux-arm64"
        sha256 "15d659cfc71f0280b6c653b7d46a94db15fb218c1f56045f785651f863351258"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.836.0/treehouse-linux-arm64"
        sha256 "141b53191d92b190c2bbf25866c427c7a6413cba97432422b6af53baa0197837"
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
    # aterm is the old name, kept for one release window (COI-3950).
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
