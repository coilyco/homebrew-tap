class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.808.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.808.0/aos-darwin-arm64"
    sha256 "bf69182759094b62bebed46b8971a568bc61dae8bdd18797a7d119d2a96f9335"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.808.0/aoscompose-darwin-arm64"
      sha256 "bf69182759094b62bebed46b8971a568bc61dae8bdd18797a7d119d2a96f9335"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.808.0/aosguard-darwin-arm64"
      sha256 "14b2b4f359ed3c01d2adb73ee6b86ed378a15f58fbc473b1b46b3d50e369f77a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.808.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "79e1ae76d7782a47c9a106b0cb008fe27d57e50ff5793a43b1cb42ee3bf2e720"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.808.0/aos-linux-amd64"
      sha256 "13c48be3538d8703b6405f1147b39b31fec85908a1e3f6e4bc8cad5e352a0bff"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.808.0/aoscompose-linux-amd64"
        sha256 "13c48be3538d8703b6405f1147b39b31fec85908a1e3f6e4bc8cad5e352a0bff"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.808.0/aosguard-linux-amd64"
        sha256 "1519f981f1dc47c968539ba79690baa5b268f181f396a4e380e9f616bdb57460"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.808.0/treehouse-linux-amd64"
        sha256 "023f5275e321bff522c6d5b693b5c2fc22cfdea431937f5749709fa7e3aba487"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.808.0/aos-linux-arm64"
      sha256 "aca7f9684c5142763c27b8a3c633f1d041923789c2256d343805d1323ad92904"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.808.0/aoscompose-linux-arm64"
        sha256 "aca7f9684c5142763c27b8a3c633f1d041923789c2256d343805d1323ad92904"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.808.0/aosguard-linux-arm64"
        sha256 "c62f8d7d8459865bb378ec016a277ba72635a1f13ea65cf86396ace674d3a82d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.808.0/treehouse-linux-arm64"
        sha256 "2f743c767da4b5a4f62622214a72880300962666982189e24cb01cbb0ca1d7e2"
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
