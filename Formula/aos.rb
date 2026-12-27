class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1097.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1097.0/aos-darwin-arm64"
    sha256 "b317128292aa0ca9dc681c6e678b4cf9211fc8f48c488acddaf800ad9ffccc15"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1097.0/aoscompose-darwin-arm64"
      sha256 "b317128292aa0ca9dc681c6e678b4cf9211fc8f48c488acddaf800ad9ffccc15"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1097.0/aosguard-darwin-arm64"
      sha256 "1b0874c068cd37601adeddaf9f2323d181bc7b20373757e54e74f411315cc5ba"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1097.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f197832a63dededf96e71eedaaba6a7ae04488b508084d18705454ed5c1b8813"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1097.0/aos-linux-amd64"
      sha256 "b86ac8b4b21c0be759f8f053f3ae42d351c87433f99d399fcadd17a3b005dbb4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1097.0/aoscompose-linux-amd64"
        sha256 "b86ac8b4b21c0be759f8f053f3ae42d351c87433f99d399fcadd17a3b005dbb4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1097.0/aosguard-linux-amd64"
        sha256 "5a16255e4fa907ff411a726669aaa8441bf1a5e1aca21b131c139a000a300e6a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1097.0/treehouse-linux-amd64"
        sha256 "ef8b20819eb7e811a97b19754388066a42f5fa310fbe93ab991dc53d502d0c6d"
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
