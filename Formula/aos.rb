class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.664.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.664.0/aos-darwin-arm64"
    sha256 "ff39d11e62961b135522d005601d3410a2b47fab7e0f19bcbfe429928c3d67ac"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.664.0/aoscompose-darwin-arm64"
      sha256 "ff39d11e62961b135522d005601d3410a2b47fab7e0f19bcbfe429928c3d67ac"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.664.0/aosguard-darwin-arm64"
      sha256 "9cc5832ecec766381bb9734fe225efd91be574532191a51ccf1590edfb38afc9"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.664.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "53a142d26ec18e875e43c7d0ac0f819e39b420d3112b849470833bce9310c569"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.664.0/aos-linux-amd64"
      sha256 "6474abeb3a34aa9ce3a55c4b177bf48e184f6de8e2986de1b997c2527f1083a1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.664.0/aoscompose-linux-amd64"
        sha256 "6474abeb3a34aa9ce3a55c4b177bf48e184f6de8e2986de1b997c2527f1083a1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.664.0/aosguard-linux-amd64"
        sha256 "4be6089f37fd9f1bdede217da4c47998a35a4e7204b486c38a96349f72bc6965"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.664.0/aterm-linux-amd64"
        sha256 "8718753d37ccb071086b07ec251aa5d236e52e88b1d64dc8e7bbc09fdc53db5b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.664.0/aos-linux-arm64"
      sha256 "dbf34fe26168fa68a1419862999c1edc95915161f0f76ce89b3b40df611edb58"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.664.0/aoscompose-linux-arm64"
        sha256 "dbf34fe26168fa68a1419862999c1edc95915161f0f76ce89b3b40df611edb58"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.664.0/aosguard-linux-arm64"
        sha256 "e88e075d30c41cfb9b4473908ab37ead10fc3d1127d044c3d0ca1ef64d37711e"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.664.0/aterm-linux-arm64"
        sha256 "d9300509c5701b9f74ddd291c2d66f9ed2bac9c92b9618d93f837c963c62a78d"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
