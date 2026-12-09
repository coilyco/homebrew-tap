class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.793.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.793.0/aos-darwin-arm64"
    sha256 "a618acd023e1eccbf834feab1292abb14410ca5eb525ae8047c4ab08d9f1ba53"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.793.0/aoscompose-darwin-arm64"
      sha256 "a618acd023e1eccbf834feab1292abb14410ca5eb525ae8047c4ab08d9f1ba53"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.793.0/aosguard-darwin-arm64"
      sha256 "0685c5d594337f02aa56eb9a8390b8b6db4387f40d783fc0ea8e45e85ac2ce29"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.793.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "6a672ea3aa6a0aa4037659ce6896b1602d9e7f68171751908b7e0ec98f5cc3d8"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.793.0/aos-linux-amd64"
      sha256 "0ea568eaf841285ee449963f59a2151930755118911e04ac4d50d6bee97813ee"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.793.0/aoscompose-linux-amd64"
        sha256 "0ea568eaf841285ee449963f59a2151930755118911e04ac4d50d6bee97813ee"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.793.0/aosguard-linux-amd64"
        sha256 "0c5db0b1fbe894e19103fc1142c300119cc8c505470426d3d14e0c97d649aed2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.793.0/treehouse-linux-amd64"
        sha256 "10ad7c25d91b2066a5e2a97a17bcb2ac0556aeca01847f4079139ce1fdfd60c5"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.793.0/aos-linux-arm64"
      sha256 "482e6c1035a90a9cba25f9a294b0c80e074c733d55e73e887fe210418b98daa8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.793.0/aoscompose-linux-arm64"
        sha256 "482e6c1035a90a9cba25f9a294b0c80e074c733d55e73e887fe210418b98daa8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.793.0/aosguard-linux-arm64"
        sha256 "e4fa65281eb3cc512c7923179a88211ae87362393fc88d8bc791fda7cb57685f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.793.0/treehouse-linux-arm64"
        sha256 "449d6625283ae0f7af15d84e4e7f7810a28c5d4b9f40f0d20a723246fb6f91d1"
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
