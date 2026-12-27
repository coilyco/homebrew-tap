class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1106.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1106.0/aos-darwin-arm64"
    sha256 "3bc11dfa9d78ab5913591ee2ab203fec6bc9bcbb5a1511d9124a82631bc422da"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1106.0/aoscompose-darwin-arm64"
      sha256 "3bc11dfa9d78ab5913591ee2ab203fec6bc9bcbb5a1511d9124a82631bc422da"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1106.0/aosguard-darwin-arm64"
      sha256 "b4f121a8f23281718cf4c1e757cc2d6e4526c52cd8e73f703251950023065bef"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1106.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "fc1bab6f143e67268121f4f773fe5d93262329cba3d413bd5486c267afae1692"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1106.0/aos-linux-amd64"
      sha256 "4cc0c7afadfc56ba54b708458f909ee633b1133765cda56d243475a2354c3e1a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1106.0/aoscompose-linux-amd64"
        sha256 "4cc0c7afadfc56ba54b708458f909ee633b1133765cda56d243475a2354c3e1a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1106.0/aosguard-linux-amd64"
        sha256 "d2f72bf7efc4d1a2ccb647bad80f0c4029c7115c77a41d6a5481e753d5c6b25f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1106.0/treehouse-linux-amd64"
        sha256 "b9e442c2b9270046f5ba4526f6760ff1a3de3789f72b2193c8601bf72ee52ce1"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1106.0/aos-linux-arm64"
      sha256 "9d82f8fbc29d9a3b8ab21754d2e0c81142167468a52d637e64fbf3d5477a7bbd"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1106.0/aoscompose-linux-arm64"
        sha256 "9d82f8fbc29d9a3b8ab21754d2e0c81142167468a52d637e64fbf3d5477a7bbd"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1106.0/aosguard-linux-arm64"
        sha256 "0650f64617bf00d14d7847ab2ce8c7d24e657f0331bd27f229c1808170d323ed"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1106.0/treehouse-linux-arm64"
        sha256 "8e7c07ffd21224ba382dc69cc5016176ea792b7f9627a284becbc041d51571e5"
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
