class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1054.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1054.0/aos-darwin-arm64"
    sha256 "d8ebb279d4ce9c3dbdee3f2fa60a9dfa3b0da8e48db93875fd247c26acac763c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1054.0/aoscompose-darwin-arm64"
      sha256 "d8ebb279d4ce9c3dbdee3f2fa60a9dfa3b0da8e48db93875fd247c26acac763c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1054.0/aosguard-darwin-arm64"
      sha256 "0518854d438726eea6c27e0e4af76a42a23585ebb468686415a1466915215ab8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1054.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e458ec74755d78d46d1748a7dd6e235fb5b76cd7c3788e0d587c122dad7a2a4e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1054.0/aos-linux-amd64"
      sha256 "50d1823b414419df573c63abd22c27dd3f05389eefac7cfaeaa87e49a0490a82"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1054.0/aoscompose-linux-amd64"
        sha256 "50d1823b414419df573c63abd22c27dd3f05389eefac7cfaeaa87e49a0490a82"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1054.0/aosguard-linux-amd64"
        sha256 "9c4219f9b565e3b67da66efb4dfcd5f99b876da8b347d4052e84aff1ca415aef"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1054.0/treehouse-linux-amd64"
        sha256 "6fb77c11a50c5a38360cf029db59e93e9fdf69cbc0ac2b530ac3ac5b602e12d9"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1054.0/aos-linux-arm64"
      sha256 "eec72357df2b0d79720ffd79d7bfe110419b5cb3ac0a29b6b7fd09b8cebcca19"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1054.0/aoscompose-linux-arm64"
        sha256 "eec72357df2b0d79720ffd79d7bfe110419b5cb3ac0a29b6b7fd09b8cebcca19"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1054.0/aosguard-linux-arm64"
        sha256 "331b6a5a006494951a763c104b83754e79ecec912a7326ef65360bce21629ee1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1054.0/treehouse-linux-arm64"
        sha256 "9edf93c726947f9c64a40c98f452a7f9830fa9d8b503f265cecf57805ecb362c"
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
