class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.907.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.907.0/aos-darwin-arm64"
    sha256 "b284571980ab5f9c797f92a922667cacb49235aa9ddf4f91cd51b598434ff8b8"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.907.0/aoscompose-darwin-arm64"
      sha256 "b284571980ab5f9c797f92a922667cacb49235aa9ddf4f91cd51b598434ff8b8"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.907.0/aosguard-darwin-arm64"
      sha256 "62ac2a19ef1fe583fb4fdab5c1a6027bb6b53aec67862fe58f84b6bd8b6a3e1e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.907.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0b0a294530609161bb2b5b81cfb6b401ac1903afe94f51e54b8ba906fbafddd2"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.907.0/aos-linux-amd64"
      sha256 "722d642a8a51e7e69be375ab52fb063078796e94421f64d3e55b3d16c99bfa9f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.907.0/aoscompose-linux-amd64"
        sha256 "722d642a8a51e7e69be375ab52fb063078796e94421f64d3e55b3d16c99bfa9f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.907.0/aosguard-linux-amd64"
        sha256 "3d7578529ecac0e76029b657dc7d50ff96b399f4446fa215817ad23d266c4c43"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.907.0/treehouse-linux-amd64"
        sha256 "3ff6339ef9eb3eb05c8202689f90005c60183c5a1f8dbe4b693b8f05c91cab55"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.907.0/aos-linux-arm64"
      sha256 "5d07e58e22186e255dea92f167c6b5572d7ecc3c9d4e597c8d2e84227483beb9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.907.0/aoscompose-linux-arm64"
        sha256 "5d07e58e22186e255dea92f167c6b5572d7ecc3c9d4e597c8d2e84227483beb9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.907.0/aosguard-linux-arm64"
        sha256 "cd392ee6ff0aeab61846bf56ce87ebdb5378690aec70db0f8a70b45a240415e4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.907.0/treehouse-linux-arm64"
        sha256 "326e1afd23aa2412ef3f2a7183251eb9885a08e282df6443fdb9ab309d541f02"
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
