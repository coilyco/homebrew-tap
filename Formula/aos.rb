class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.726.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.726.0/aos-darwin-arm64"
    sha256 "2567e788a8ec160de9e13c99ac168b72dd0d44f3bc940ea6c91b1d5c47470897"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.726.0/aoscompose-darwin-arm64"
      sha256 "2567e788a8ec160de9e13c99ac168b72dd0d44f3bc940ea6c91b1d5c47470897"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.726.0/aosguard-darwin-arm64"
      sha256 "f9181ef710b96284649b55a3a0c946076eb674aab8ee605d41e189bf221caeb1"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.726.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "003b022ce1d6fbfe1ebe84f2d3426dc305e98f0def1cb97850b41ca60eeb8791"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.726.0/aos-linux-amd64"
      sha256 "75fac9d6eef78e884f581110dbeb6b0e3e065b99dec11760a5134307d2b59000"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.726.0/aoscompose-linux-amd64"
        sha256 "75fac9d6eef78e884f581110dbeb6b0e3e065b99dec11760a5134307d2b59000"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.726.0/aosguard-linux-amd64"
        sha256 "3bd6cb66f79a416c420d1f6f8af281938e7a9e93de312c7f2ee32b670ece0011"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.726.0/treehouse-linux-amd64"
        sha256 "5b17161a785c4e9a8cf46474626b387e0e68d0a99df929a2f92a9e4e528db64b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.726.0/aos-linux-arm64"
      sha256 "ca45def819833bfb00ccfb305d43edf0c97b50dc514d91493461da8f8dd7aa27"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.726.0/aoscompose-linux-arm64"
        sha256 "ca45def819833bfb00ccfb305d43edf0c97b50dc514d91493461da8f8dd7aa27"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.726.0/aosguard-linux-arm64"
        sha256 "82f1438ae336732ece0425f40796d46e8c212ad5ec535cf4e7506e117cbfae2d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.726.0/treehouse-linux-arm64"
        sha256 "f5a1e9f2aa1d5420d0a17d4ab69d4999a5262c2c19f2ce9d8c104ac8eb76968b"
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
