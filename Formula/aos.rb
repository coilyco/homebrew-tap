class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.931.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.931.0/aos-darwin-arm64"
    sha256 "c77cc3d257e192745bbe6fba3cc4a035201182e9b1ae33f5c562b957d1cefaa9"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.931.0/aoscompose-darwin-arm64"
      sha256 "c77cc3d257e192745bbe6fba3cc4a035201182e9b1ae33f5c562b957d1cefaa9"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.931.0/aosguard-darwin-arm64"
      sha256 "c040be2f4fbbd59997a88d05b7c71f27432a7be759f9d2ae758438d3e1e017a3"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.931.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ec5e4777bc1a3eac471198882823cafc899d181019dc59ce12e029b97e4944f8"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.931.0/aos-linux-amd64"
      sha256 "caba89edeaf7176bd4c81c04c09331f9fd4606d3556720ad295585c72116fc91"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.931.0/aoscompose-linux-amd64"
        sha256 "caba89edeaf7176bd4c81c04c09331f9fd4606d3556720ad295585c72116fc91"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.931.0/aosguard-linux-amd64"
        sha256 "a512a3dd04ad94dfaac777b8003ccad22702d42e992509326d6cff4662385f89"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.931.0/treehouse-linux-amd64"
        sha256 "6c0451d1e9836a12b958a81a92c9b11972ef199c143231d31d96d3ec8351c426"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.931.0/aos-linux-arm64"
      sha256 "ff7a5c7fda64326f700141b9b89ecbe221400ed04f05e526e4c4a07e6037655a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.931.0/aoscompose-linux-arm64"
        sha256 "ff7a5c7fda64326f700141b9b89ecbe221400ed04f05e526e4c4a07e6037655a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.931.0/aosguard-linux-arm64"
        sha256 "1ab7724047236ec15a8f08eaae45479a72cff46d975804690bcc75301e15979d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.931.0/treehouse-linux-arm64"
        sha256 "a07ccb612abd3f2e347fb59bf0477cc823916da880fd79530bb5351684b40b51"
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
