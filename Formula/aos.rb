class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.957.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.957.0/aos-darwin-arm64"
    sha256 "c7c010559f04f1d3832a8e29df4ec85f488536e8f9ef18c88aed3bf4622d6ef9"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.957.0/aoscompose-darwin-arm64"
      sha256 "c7c010559f04f1d3832a8e29df4ec85f488536e8f9ef18c88aed3bf4622d6ef9"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.957.0/aosguard-darwin-arm64"
      sha256 "47a7ada207026abf617556d5abc754980ce713b8bef45532fbdf93ad9f6e9b7f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.957.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "16e78e6f799691ec95edc86b14a63ab4854ad4df9b19ea07715aee5f670710cc"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.957.0/aos-linux-amd64"
      sha256 "10d8fc43f7bb518c5c4223497a833f4d783e450245c4112b27f20ccf5bb642ea"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.957.0/aoscompose-linux-amd64"
        sha256 "10d8fc43f7bb518c5c4223497a833f4d783e450245c4112b27f20ccf5bb642ea"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.957.0/aosguard-linux-amd64"
        sha256 "74255e5037855850072b2d38133b15a662e168fdbd5456c37c1e07ab13baf355"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.957.0/treehouse-linux-amd64"
        sha256 "edd488c4aa4866c22f1660f3485e29a359378b963ef9c3638b38c8e4dc8d7349"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.957.0/aos-linux-arm64"
      sha256 "33323096a88308ffc9b07853d7d559c8afc8428f0879a1667916dcfdf974c9ce"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.957.0/aoscompose-linux-arm64"
        sha256 "33323096a88308ffc9b07853d7d559c8afc8428f0879a1667916dcfdf974c9ce"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.957.0/aosguard-linux-arm64"
        sha256 "33a94c272d095fed6f55daa65900e6776a298b6af7e7fb70f4163791db650fb0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.957.0/treehouse-linux-arm64"
        sha256 "563d293c2ea7cb5cd15771c1b32d917558a9b7f6353de45450c4b95a0c69240f"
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
