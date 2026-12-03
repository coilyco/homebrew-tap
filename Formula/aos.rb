class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.765.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.765.0/aos-darwin-arm64"
    sha256 "9a6684c5832fcc1d3760a46a071b47e2c101bf8665faa3157f9cfe5c6920ad06"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.765.0/aoscompose-darwin-arm64"
      sha256 "9a6684c5832fcc1d3760a46a071b47e2c101bf8665faa3157f9cfe5c6920ad06"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.765.0/aosguard-darwin-arm64"
      sha256 "a598ca8967acb8a457d0768af64fea83b958dcf138281fe19f07278aa20dd4d7"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.765.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "fff42facd2962945fd97f7640cb3f3f66e63843fecf43260a320bf612caeb999"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.765.0/aos-linux-amd64"
      sha256 "c8f630af22860a0644421667debe49e2e08cab8bd10ca1f500d5b4c3de0abb59"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.765.0/aoscompose-linux-amd64"
        sha256 "c8f630af22860a0644421667debe49e2e08cab8bd10ca1f500d5b4c3de0abb59"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.765.0/aosguard-linux-amd64"
        sha256 "27cd1d6f4f9dba519f5575f1a3073484c48961756e7465a2c88c65f11a0629fc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.765.0/treehouse-linux-amd64"
        sha256 "0ad4c4381bd387568643280746d464da6f97cc485a7ca3a447d2b57e3d50de1a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.765.0/aos-linux-arm64"
      sha256 "ce6778eac3a94e3f7d484e1f7bd5eb4372e4b265ce22484893f5f6293351ac9f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.765.0/aoscompose-linux-arm64"
        sha256 "ce6778eac3a94e3f7d484e1f7bd5eb4372e4b265ce22484893f5f6293351ac9f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.765.0/aosguard-linux-arm64"
        sha256 "fd09adaf99998e0b6c093bf9f627cf2701f555c9289ec4d853b94b62c4c0d81e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.765.0/treehouse-linux-arm64"
        sha256 "9cf7a0024b12dd8fc783b3886f088e6ac8e07ad7a544d4498f8a97ea136c060e"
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
