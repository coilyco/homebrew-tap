class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1142.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1142.0/aos-darwin-arm64"
    sha256 "8c87f83006c9e4cac57348f37f9edb10b8254ca25de308d6b66f682beb4dd28a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1142.0/aoscompose-darwin-arm64"
      sha256 "8c87f83006c9e4cac57348f37f9edb10b8254ca25de308d6b66f682beb4dd28a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1142.0/aosguard-darwin-arm64"
      sha256 "196bb22c3164424e84cef7c714ed436d12c5322cb84672a568d8a2e72a027075"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1142.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "728ee01a424b691ea30ed1ed4c3ec2c1bc375595fb649a41ac1289acc41e72e8"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1142.0/aos-linux-amd64"
      sha256 "a3ae07751f56466b62cc727f1c0b474b29d5955bd1e90231a4874a665bded7cb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1142.0/aoscompose-linux-amd64"
        sha256 "a3ae07751f56466b62cc727f1c0b474b29d5955bd1e90231a4874a665bded7cb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1142.0/aosguard-linux-amd64"
        sha256 "ffd7e680f91df1fb39342a6497486ae31f90c43ea951cb8ad600204fa7085a65"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1142.0/treehouse-linux-amd64"
        sha256 "448d5b09358a90e0d409a5e51234359138dfcf918ccc86e63608ee1ece99e154"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1142.0/aos-linux-arm64"
      sha256 "72113c2b066fa5274cd3c5920fdfc6d93d61702d21399c5cb2ddfc80fac1907d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1142.0/aoscompose-linux-arm64"
        sha256 "72113c2b066fa5274cd3c5920fdfc6d93d61702d21399c5cb2ddfc80fac1907d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1142.0/aosguard-linux-arm64"
        sha256 "6ef20953af5f99bcab314023dc3264eb8f34dfaf4e4f39b5dfacc730578ca7de"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1142.0/treehouse-linux-arm64"
        sha256 "c585edfd5637b37e3996444f4d30bcbc099402a46f53a77725a8f67007c88b96"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
