class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.953.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.953.0/aos-darwin-arm64"
    sha256 "739d5f14da19894d44d0672f5b3cdf30260224f53c070a27ea9193452486a7dc"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.953.0/aoscompose-darwin-arm64"
      sha256 "739d5f14da19894d44d0672f5b3cdf30260224f53c070a27ea9193452486a7dc"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.953.0/aosguard-darwin-arm64"
      sha256 "d925f72b0517c28950c965d94fdb6dccd37e652ed8d017076e6dbff64ef31d19"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.953.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "5421f75d2e7fa77594176de02558a9021998e27cedc8eb0524d24a36a4ab6a5c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.953.0/aos-linux-amd64"
      sha256 "009aad69b940aa8e2d0e204143bcddf70853034147e6a60e7f76f82941dcd1bc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.953.0/aoscompose-linux-amd64"
        sha256 "009aad69b940aa8e2d0e204143bcddf70853034147e6a60e7f76f82941dcd1bc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.953.0/aosguard-linux-amd64"
        sha256 "bd3e903a11d418d2b9edfab431fda1db435b1b97ff51bbe86b3525f42b0b283e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.953.0/treehouse-linux-amd64"
        sha256 "22cf277ad7fd53c066f9f7ceeb1793bdcc803f87e7b3d7b31ee2fa7bfc1603b2"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.953.0/aos-linux-arm64"
      sha256 "d4f79e54498ee2f29140721aca54033596fdd3b337f7938bdcaa3b2477be1600"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.953.0/aoscompose-linux-arm64"
        sha256 "d4f79e54498ee2f29140721aca54033596fdd3b337f7938bdcaa3b2477be1600"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.953.0/aosguard-linux-arm64"
        sha256 "70eb1fd5dc8120b18102cccfa6d1274736bcba2f1e0aca1917ba3011b454a316"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.953.0/treehouse-linux-arm64"
        sha256 "6a96231a47ee6676ffe86fbb79b43a9099bc5dfcf52f157cf370f11e8fdd025c"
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
