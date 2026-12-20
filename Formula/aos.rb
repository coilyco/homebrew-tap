class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.984.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.984.0/aos-darwin-arm64"
    sha256 "ae57d66572392fa4941ca6d1068769413f0b933a13c570ff3f247edd3c1b7eb7"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.984.0/aoscompose-darwin-arm64"
      sha256 "ae57d66572392fa4941ca6d1068769413f0b933a13c570ff3f247edd3c1b7eb7"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.984.0/aosguard-darwin-arm64"
      sha256 "eca95a2d4448b46e0de31648be28a47ad867649772fdd32a90e4fd89e1ff3d74"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.984.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "a948e5758eb255410fc9f6f456f1517fcbb6bb1821cdadb520733617e70f7628"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.984.0/aos-linux-amd64"
      sha256 "9b5cc626d68d3c0112bef11d2085cd388e1efdaf142f7ae88d63da2726d2a80b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.984.0/aoscompose-linux-amd64"
        sha256 "9b5cc626d68d3c0112bef11d2085cd388e1efdaf142f7ae88d63da2726d2a80b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.984.0/aosguard-linux-amd64"
        sha256 "c5817b10b29baf74c12f39b70eaa77c1a38ce0bd9e865a9389c5209fac466451"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.984.0/treehouse-linux-amd64"
        sha256 "700077c89d5746d7530c89624d2660cf5f22872cf649ac25d6ca73f82fe7b998"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.984.0/aos-linux-arm64"
      sha256 "2ace18142b510e6037fb850196c5f3be4dce762c01898e1a30b47101ddb7ef47"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.984.0/aoscompose-linux-arm64"
        sha256 "2ace18142b510e6037fb850196c5f3be4dce762c01898e1a30b47101ddb7ef47"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.984.0/aosguard-linux-arm64"
        sha256 "d16bda879a0199b32b300eca7f0afcf0901af961f4fcaf470c1b8c1955e42541"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.984.0/treehouse-linux-arm64"
        sha256 "2a888832438798b2665bfbdfa80f3cdc8358538808c28c10e926ab3fb0c75b18"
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
