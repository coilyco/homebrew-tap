class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.845.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.845.0/aos-darwin-arm64"
    sha256 "6facafdda26e80f9117ed90a4e70fadd9e29aab5cf7cc530e095f9376f317671"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.845.0/aoscompose-darwin-arm64"
      sha256 "6facafdda26e80f9117ed90a4e70fadd9e29aab5cf7cc530e095f9376f317671"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.845.0/aosguard-darwin-arm64"
      sha256 "5da8bfad0381f04f4c8c09345d28aae1205860b6e3a2ba05a07ad8ad4fa1da1e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.845.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "914e0777af1f79f5d9b794923956411941dbaf8f1c5527eb8d2af19d310dc0b1"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.845.0/aos-linux-amd64"
      sha256 "351b7173466d0f5209cb8b17903ecddadf40ec47f07811d175b3fcd7150d191d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.845.0/aoscompose-linux-amd64"
        sha256 "351b7173466d0f5209cb8b17903ecddadf40ec47f07811d175b3fcd7150d191d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.845.0/aosguard-linux-amd64"
        sha256 "e7dddebcb31285c71c3e3a2c8e143fc7fcedf292920ddc90db0870a300523f82"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.845.0/treehouse-linux-amd64"
        sha256 "35326fe816b9bccb8b27829b28ea10052c76008a8e15603e4fedd8112ea49d79"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.845.0/aos-linux-arm64"
      sha256 "36c762815403ed0be86b348c6742f3b5396d043fc10caafb2cf91fae340e63a9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.845.0/aoscompose-linux-arm64"
        sha256 "36c762815403ed0be86b348c6742f3b5396d043fc10caafb2cf91fae340e63a9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.845.0/aosguard-linux-arm64"
        sha256 "122da64051597e6417432f95f501bbb6472249066d2907c49df190369b8ace5c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.845.0/treehouse-linux-arm64"
        sha256 "8b7481f3d4255ed239a3c1c3f38d469499d08857d40b2a887cfa66dbc5bcd726"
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
