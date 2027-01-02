class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1215.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1215.0/aos-darwin-arm64"
    sha256 "12cf5dbd6048234dd953eac0a09e5da7cb0f50bb3a9fbf5e63668d0795f207ea"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1215.0/aoscompose-darwin-arm64"
      sha256 "12cf5dbd6048234dd953eac0a09e5da7cb0f50bb3a9fbf5e63668d0795f207ea"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1215.0/aosguard-darwin-arm64"
      sha256 "b10c0093a5d4644b044ca3824835761fa7a0bbfe62927eb11fc8072b644b0b6c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1215.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "9d4507a32fb17474f40655d25a7f8b66e4965ff0d9d464318f157323f8e87262"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1215.0/aos-linux-amd64"
      sha256 "5eed0c8098bb431111a880c6c01093e7c7c60d44dbd698cfad8e3f7dec499b37"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1215.0/aoscompose-linux-amd64"
        sha256 "5eed0c8098bb431111a880c6c01093e7c7c60d44dbd698cfad8e3f7dec499b37"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1215.0/aosguard-linux-amd64"
        sha256 "5bc55c1f2fff48bec21bd11bc7ccdf1947ddab9fbe0f469bc922d4a300037f13"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1215.0/treehouse-linux-amd64"
        sha256 "00ec57e5798c673f450438c43733a3d5834e6fd85b0e75fd8960c90a3bcd3407"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1215.0/aos-linux-arm64"
      sha256 "65ec3178ba4b6303373b722cb742f5930307fb42aa7be4f139c1999e58ec46b9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1215.0/aoscompose-linux-arm64"
        sha256 "65ec3178ba4b6303373b722cb742f5930307fb42aa7be4f139c1999e58ec46b9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1215.0/aosguard-linux-arm64"
        sha256 "15eea79979c1de2ab5a894e0eaee8aab9d5320b23080699868431665afcb9fa7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1215.0/treehouse-linux-arm64"
        sha256 "69bd389baf7dd9bfaeb6b5fea7001f88d2281af134fc57b27cb6e5f727cc0d60"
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
