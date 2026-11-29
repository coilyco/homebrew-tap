class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.712.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.712.0/aos-darwin-arm64"
    sha256 "c1bc9d2edc9d5a80fa5289969d6c8071383b4dfe21c99e2574807d471c47317c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.712.0/aoscompose-darwin-arm64"
      sha256 "c1bc9d2edc9d5a80fa5289969d6c8071383b4dfe21c99e2574807d471c47317c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.712.0/aosguard-darwin-arm64"
      sha256 "469dd36d37b70da76f2ad637cde7c798b1a43349c9bf14cad14756089df0ece8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.712.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a688cde74c91d56ccbf77be8cf458b1ac99d94290ab751a759655fc37ee77a96"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.712.0/aos-linux-amd64"
      sha256 "e9f6efce93d68cc9d64b5e66767f1a12b656c3d67884e86f9a7f10f6b5ebcd3e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.712.0/aoscompose-linux-amd64"
        sha256 "e9f6efce93d68cc9d64b5e66767f1a12b656c3d67884e86f9a7f10f6b5ebcd3e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.712.0/aosguard-linux-amd64"
        sha256 "46694a54623df966d469839d4a80441c5f85157f7278fc4ca09ec2c502108949"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.712.0/treehouse-linux-amd64"
        sha256 "ab6826e8da2dcdf4927a5e98b10ce2be33f32849433997f92a37820deaf48691"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.712.0/aos-linux-arm64"
      sha256 "270e0c72b085bf5763241e4d1ba84a9a7f32033649544d03d56fcb748fda8eab"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.712.0/aoscompose-linux-arm64"
        sha256 "270e0c72b085bf5763241e4d1ba84a9a7f32033649544d03d56fcb748fda8eab"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.712.0/aosguard-linux-arm64"
        sha256 "e671fe3469324517dd60cd4e2c921c2e6b7cbaf68845a5c21eece07bdd3dd732"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.712.0/treehouse-linux-arm64"
        sha256 "c97510e90c49e0b386e181a27f818038ea93410a61e43d9f299a506520e520f4"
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
