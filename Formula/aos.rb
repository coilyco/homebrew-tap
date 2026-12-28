class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1125.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1125.0/aos-darwin-arm64"
    sha256 "676542889fb69fd16221e7175e49e6b2d9664c65f92b57e28a1244467f3966a8"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1125.0/aoscompose-darwin-arm64"
      sha256 "676542889fb69fd16221e7175e49e6b2d9664c65f92b57e28a1244467f3966a8"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1125.0/aosguard-darwin-arm64"
      sha256 "f00eacfaa640eeccd9ffec4089d5401db2cba1bd3c84cc2eb75c03e9516f21ef"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1125.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "646c7a8ab4cd0a88b485d53e5df2d636d57fdb2946e7ad31782f162bbcb5161f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1125.0/aos-linux-amd64"
      sha256 "aba7f72ac02249bba8ee89850fc59c84d763dd37fca61a1b0ffe9c3c25c2d9b5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1125.0/aoscompose-linux-amd64"
        sha256 "aba7f72ac02249bba8ee89850fc59c84d763dd37fca61a1b0ffe9c3c25c2d9b5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1125.0/aosguard-linux-amd64"
        sha256 "0f0020bc8d3f548d4bd8cae48fe87b22f4a04f2d08226653ccd803716a6c0acd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1125.0/treehouse-linux-amd64"
        sha256 "fd17a7f45f5af6615c455971ee2627c6e223a1ec61819de6cfd33e92842bd772"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1125.0/aos-linux-arm64"
      sha256 "803ccbfd153ac93d88318679a3676c2d3c52c2b10122ad589be08e47df06d241"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1125.0/aoscompose-linux-arm64"
        sha256 "803ccbfd153ac93d88318679a3676c2d3c52c2b10122ad589be08e47df06d241"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1125.0/aosguard-linux-arm64"
        sha256 "44786fb5d6d46d0c8bdbdd97a5ea72bf365fe0190268ee6d3b7fb5d47e2c2696"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1125.0/treehouse-linux-arm64"
        sha256 "4b18e677fd8a2e502f8cd2a150cf4883b15e4d09caa7cfaabaeaf045852038a8"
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
