class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.787.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.787.0/aos-darwin-arm64"
    sha256 "4e6422f15db6a6433045fa4f575998cf81b6950c348c6aa709bf139c75425c43"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.787.0/aoscompose-darwin-arm64"
      sha256 "4e6422f15db6a6433045fa4f575998cf81b6950c348c6aa709bf139c75425c43"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.787.0/aosguard-darwin-arm64"
      sha256 "0a73d7145cd80c260d9773a3d1c61fa0089eaa54ae0becf569c6b36fe6e1d4b4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.787.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "407223d0bd660d75d275b0d8cae420afe726ad64192eb768f4a2261687099e8f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.787.0/aos-linux-amd64"
      sha256 "af9f2e0fc7ce560e386ef488f699641d8fc6b431ba29c3b85bcccf0686391417"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.787.0/aoscompose-linux-amd64"
        sha256 "af9f2e0fc7ce560e386ef488f699641d8fc6b431ba29c3b85bcccf0686391417"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.787.0/aosguard-linux-amd64"
        sha256 "15c7142104616267092ad73b5fea0e6b1762bf828c3c4ff95c9a6f38310bc8f8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.787.0/treehouse-linux-amd64"
        sha256 "b41d32984a03f8c642f251f0579cb40f0ceae90b439c6feab898c723f37f2b7a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.787.0/aos-linux-arm64"
      sha256 "e0b018e3e0fcba57086030af2e06de1106e1764d3858f6d9ae2c6ff71a8f6e3d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.787.0/aoscompose-linux-arm64"
        sha256 "e0b018e3e0fcba57086030af2e06de1106e1764d3858f6d9ae2c6ff71a8f6e3d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.787.0/aosguard-linux-arm64"
        sha256 "0dcc816c0fca2e8a76e15c037f381b45a612d053e79a9e6a7e543fb3e6797c58"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.787.0/treehouse-linux-arm64"
        sha256 "10b8e08a260e75e001dfdcff8d37fc73c716119b576c1fae885927b7232a0c23"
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
