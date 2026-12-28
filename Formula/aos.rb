class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1138.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1138.0/aos-darwin-arm64"
    sha256 "c3bb691665b1a55c1a5dcacdcf836a2d9f609f079c471216e8d2159ca212b07b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1138.0/aoscompose-darwin-arm64"
      sha256 "c3bb691665b1a55c1a5dcacdcf836a2d9f609f079c471216e8d2159ca212b07b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1138.0/aosguard-darwin-arm64"
      sha256 "16e18857c98a3c9e8a2215728cd2d47fdee9e0c19449a111ee698b1836a7a427"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1138.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "5b63ba3d5a3c5971525b8b5a68eab17bb2bd95cd2804a3fffe3ebbf22a14954a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1138.0/aos-linux-amd64"
      sha256 "e0abdddb86242c767076fd7d1da315dd878fcc4fb01b5c58db93c626cfe38523"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1138.0/aoscompose-linux-amd64"
        sha256 "e0abdddb86242c767076fd7d1da315dd878fcc4fb01b5c58db93c626cfe38523"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1138.0/aosguard-linux-amd64"
        sha256 "1275d28414b3672477bc9f2e8cd1b146bec00ad88a9dc17b06f2265f9cf3a1bb"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1138.0/treehouse-linux-amd64"
        sha256 "5ef6e84e8204aae4164737aa37951b39836d861931742754cf88c9995a5d8148"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1138.0/aos-linux-arm64"
      sha256 "251e2624990051ee0431bc3aeef941039a34130da7b3dfd4837c32f932054978"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1138.0/aoscompose-linux-arm64"
        sha256 "251e2624990051ee0431bc3aeef941039a34130da7b3dfd4837c32f932054978"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1138.0/aosguard-linux-arm64"
        sha256 "905141438e02bd76a3b327550ca48212f448e94c3a03c32702a7b81bc5f4f673"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1138.0/treehouse-linux-arm64"
        sha256 "e00953a5b030bbca6c0beacd94a3dd121363cf840d3cc35d018be9c504bde1ef"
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
