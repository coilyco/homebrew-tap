class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.706.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.706.0/aos-darwin-arm64"
    sha256 "e44ecd108c09aed04e4981fe6c99dd96eb3830d9b35b67bf615f5c9d7fe2bcfe"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.706.0/aoscompose-darwin-arm64"
      sha256 "e44ecd108c09aed04e4981fe6c99dd96eb3830d9b35b67bf615f5c9d7fe2bcfe"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.706.0/aosguard-darwin-arm64"
      sha256 "7f5923482b00ad0a20cb1c2737ca1e319b2192fda4ed2742d0d35787542fd581"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.706.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3a22b43b5335cf5df4593e880b2310c4093e45ba26891cf89ab8438e09c8a5b4"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.706.0/aos-linux-amd64"
      sha256 "d870e2a0c83b1d96f7cb9901f292e24a93a820d78fe5d07e24ed623313774148"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.706.0/aoscompose-linux-amd64"
        sha256 "d870e2a0c83b1d96f7cb9901f292e24a93a820d78fe5d07e24ed623313774148"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.706.0/aosguard-linux-amd64"
        sha256 "12f5303576aeecbe2916648fc0d1ce1575661ee7be1257122f7041e04dbe23db"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.706.0/treehouse-linux-amd64"
        sha256 "fd92fe10aa7b8b18bf4ac87510ea023d8a52a720591180bead10135569685188"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.706.0/aos-linux-arm64"
      sha256 "24aff4df408636fb18803fec9c74f83975a2714d364b725f099e28e39e765d43"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.706.0/aoscompose-linux-arm64"
        sha256 "24aff4df408636fb18803fec9c74f83975a2714d364b725f099e28e39e765d43"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.706.0/aosguard-linux-arm64"
        sha256 "bcbc5bf6e677183092b10ea9cf92138c938501c1bc471f6575f129503160513c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.706.0/treehouse-linux-arm64"
        sha256 "d8d260eeb136f9c96b7d459d91a65851b08d868e84934637352b83e411caa647"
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
