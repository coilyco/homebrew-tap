class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.718.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.718.0/aos-darwin-arm64"
    sha256 "12940f470c3fa558562e5ba39bbfccc36be384f7ec79900b1f491ea46a8587f7"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.718.0/aoscompose-darwin-arm64"
      sha256 "12940f470c3fa558562e5ba39bbfccc36be384f7ec79900b1f491ea46a8587f7"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.718.0/aosguard-darwin-arm64"
      sha256 "9f15f0154d86f7fdb367fdc9af2e12869e3ba8ed94bed6199ab5f9e08954438a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.718.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "618058c2038532dc2b113d4ffc72c06def9adb525c791544e2f4658b35dd76e9"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.718.0/aos-linux-amd64"
      sha256 "aca9ef7d211787787b552c55b25bdaf2c2f9bfc8986f027c008ee9a701794358"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.718.0/aoscompose-linux-amd64"
        sha256 "aca9ef7d211787787b552c55b25bdaf2c2f9bfc8986f027c008ee9a701794358"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.718.0/aosguard-linux-amd64"
        sha256 "e732689a04a72c630c5c555cb2338e613e8d264eb4a21e53521fd68cc1c96227"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.718.0/treehouse-linux-amd64"
        sha256 "971f7469663fbdb0b3c27c09a49fc2fba00f0c723d19fae3200721a512cac21b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.718.0/aos-linux-arm64"
      sha256 "e88eea2ea7ad58e8af3ce98185e05660f4a1398fbed08ae9bed9ea4c6d5ffa1e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.718.0/aoscompose-linux-arm64"
        sha256 "e88eea2ea7ad58e8af3ce98185e05660f4a1398fbed08ae9bed9ea4c6d5ffa1e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.718.0/aosguard-linux-arm64"
        sha256 "c7649a0d1d362016629926120693f66980e84ccdfd6c7d2a0b009a56325e7f58"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.718.0/treehouse-linux-arm64"
        sha256 "034c4c7cf144104f39ed8b03e2d569d55ba103e1bbace7ee03b80f9db80b4adf"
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
