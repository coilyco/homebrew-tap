class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.760.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.760.0/aos-darwin-arm64"
    sha256 "5984bf8a25a7dbc6058e0b990b4f59c473504954229db4e4691abf44ec567c04"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.760.0/aoscompose-darwin-arm64"
      sha256 "5984bf8a25a7dbc6058e0b990b4f59c473504954229db4e4691abf44ec567c04"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.760.0/aosguard-darwin-arm64"
      sha256 "7244c17ca541841fb02c7c2c19d4e84ebd7462bb9db81d3f4fd32219b1f2c972"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.760.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "fa1c994620f7b486792e2eba78b8d709765da402be2de0508cd23b84a3d62e2e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.760.0/aos-linux-amd64"
      sha256 "25ffd03002c9acf9299b947b3c579aa14fbf9226963f043516d0f55cfecac7a0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.760.0/aoscompose-linux-amd64"
        sha256 "25ffd03002c9acf9299b947b3c579aa14fbf9226963f043516d0f55cfecac7a0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.760.0/aosguard-linux-amd64"
        sha256 "b400bd1eb0e2cd7e68d449eaeb554c94e7d117047eeb0743dc454269bc365014"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.760.0/treehouse-linux-amd64"
        sha256 "ee3c7f8fb2380ac6c5c7b250781693d683d6da90726d8e22ee0a5bf89e8cabe7"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.760.0/aos-linux-arm64"
      sha256 "8f102b430e434dd05c791fb92ed8aa950409ad56e9282a22e4dd6f1cfdd7ff53"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.760.0/aoscompose-linux-arm64"
        sha256 "8f102b430e434dd05c791fb92ed8aa950409ad56e9282a22e4dd6f1cfdd7ff53"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.760.0/aosguard-linux-arm64"
        sha256 "97c90d2820c451f012f3e7db61eae48511e2d25511c583fbd33d2d0efe6bf163"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.760.0/treehouse-linux-arm64"
        sha256 "d23c2d42e3b4bafed0bc0a0af6c1b745c78d3d74a125f248cec6e4d5db55ba36"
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
