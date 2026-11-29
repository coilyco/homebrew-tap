class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.680.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.680.0/aos-darwin-arm64"
    sha256 "e00eb2b9927114662a05ca2483ee0f2e99ab47da77db5ab75045d56c177f9cdd"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.680.0/aoscompose-darwin-arm64"
      sha256 "e00eb2b9927114662a05ca2483ee0f2e99ab47da77db5ab75045d56c177f9cdd"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.680.0/aosguard-darwin-arm64"
      sha256 "703408e07afe69bd7ecb6241d17f6133a60673b826f375f6a18d1cc182ab7499"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.680.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ac24fda2c660feb84c6e395045477a84a926fc21c34e7962dc267468fd3a1ae5"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.680.0/aos-linux-amd64"
      sha256 "2b4a857ab7cb99324d214f899c9ef02065e78a95b2bf9abd10db05f52319d661"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.680.0/aoscompose-linux-amd64"
        sha256 "2b4a857ab7cb99324d214f899c9ef02065e78a95b2bf9abd10db05f52319d661"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.680.0/aosguard-linux-amd64"
        sha256 "f795ca57471672c73dd14c89a08d04a13404dd1551a290c45c8a734403602786"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.680.0/aterm-linux-amd64"
        sha256 "b9a202ed3043d7fe4a33b44fc000ba0b2adff355ba69141e9d972b97e0e76548"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.680.0/aos-linux-arm64"
      sha256 "40c24016d7f54f7c890a6deda21895ceaf247bd613eb717d3de9cb81d3daf1fc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.680.0/aoscompose-linux-arm64"
        sha256 "40c24016d7f54f7c890a6deda21895ceaf247bd613eb717d3de9cb81d3daf1fc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.680.0/aosguard-linux-arm64"
        sha256 "edfec15ef1b6e682e6126a06e0605998597d0d4c0d5007429d4b9cea38b05b6b"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.680.0/aterm-linux-arm64"
        sha256 "0f365049810ee9cd8d784565d022883a123ef3305cf18e5a5a4c9abe184c3e7d"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
