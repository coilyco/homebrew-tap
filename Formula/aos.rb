class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.930.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.930.0/aos-darwin-arm64"
    sha256 "1ad6ef53779f0a01bb9bd972781b8f9e5924fd946e3a037107e18caa7ae07d1c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.930.0/aoscompose-darwin-arm64"
      sha256 "1ad6ef53779f0a01bb9bd972781b8f9e5924fd946e3a037107e18caa7ae07d1c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.930.0/aosguard-darwin-arm64"
      sha256 "1e0eb487626ec877087cc83e8c4ec7a0ec9a44e110c498fdd8551e50546e1dd3"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.930.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "58fd8535044a5e580b2dcea0e67a148ac76fa17c2e08009fd33bea7707bd91ff"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.930.0/aos-linux-amd64"
      sha256 "9e1a4a648ee437bdbff834181b88b146672e035357ac4ca37d91580908a2b6b9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.930.0/aoscompose-linux-amd64"
        sha256 "9e1a4a648ee437bdbff834181b88b146672e035357ac4ca37d91580908a2b6b9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.930.0/aosguard-linux-amd64"
        sha256 "1046c1a16fff57a60b9b29fc5268fd84415d32702a8257e253313046d356015e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.930.0/treehouse-linux-amd64"
        sha256 "db5251f4495646610b9bdc3d2701438790f5088091561e0b112348a29396062c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.930.0/aos-linux-arm64"
      sha256 "0cdb183b318ae1bef23dbb63a608948532dacb6540b1465f6341494055d14d8f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.930.0/aoscompose-linux-arm64"
        sha256 "0cdb183b318ae1bef23dbb63a608948532dacb6540b1465f6341494055d14d8f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.930.0/aosguard-linux-arm64"
        sha256 "d45ea6a533607697e1a0e78274537daccf0a34b00945c8dd2d8d7bb96ac52326"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.930.0/treehouse-linux-arm64"
        sha256 "da97e7c4a15b8551a03b42e0346588677f6a2c6cf775b5a370a33217d1a42b75"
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
