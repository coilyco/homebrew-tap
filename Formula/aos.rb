class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.959.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.959.0/aos-darwin-arm64"
    sha256 "5fb539ce2380a483b99d83767d072303539d7a27b5846572a5f3a5a0019a932c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.959.0/aoscompose-darwin-arm64"
      sha256 "5fb539ce2380a483b99d83767d072303539d7a27b5846572a5f3a5a0019a932c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.959.0/aosguard-darwin-arm64"
      sha256 "f6157b842dcae640b7a9b08345a26786dbaae3d4c71fa0b10ebe24ca16b82862"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.959.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3ccc1c042f042bc972aa9ed02572e9871f8671f2664dbea70e29bebc7bb5d55d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.959.0/aos-linux-amd64"
      sha256 "d23d3dadd4044252fe1258e21c4417033de05120bc6e4c481d2cd084c4302b5d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.959.0/aoscompose-linux-amd64"
        sha256 "d23d3dadd4044252fe1258e21c4417033de05120bc6e4c481d2cd084c4302b5d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.959.0/aosguard-linux-amd64"
        sha256 "370096ec258870e9de2b0cd9f605031fc9d56882c88237dd18f5cd3fed6c26de"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.959.0/treehouse-linux-amd64"
        sha256 "ae3aba37c9f765560eaea6392adbec4f704486d1a158e7c8402ee6e113ec2fd8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.959.0/aos-linux-arm64"
      sha256 "63b5c37859fadc49cb49357c072f577a3507c752b2fdb16fd5c15ba795fc415a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.959.0/aoscompose-linux-arm64"
        sha256 "63b5c37859fadc49cb49357c072f577a3507c752b2fdb16fd5c15ba795fc415a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.959.0/aosguard-linux-arm64"
        sha256 "42814589b18e378dd3fb17b4b9e7231432d8b3bce1a32186cadfd95bd1f87db8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.959.0/treehouse-linux-arm64"
        sha256 "47e8d0b1a1c54e0cd269a3d6addee6f9163c1d7eaf2bc39806b4a97f3bd926ef"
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
