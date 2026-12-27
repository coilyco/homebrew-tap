class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1077.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1077.0/aos-darwin-arm64"
    sha256 "3932ee31041a06a1b25c10551b74b7e29edcbfbe6db277db8c88dee0eb7dd6fd"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1077.0/aoscompose-darwin-arm64"
      sha256 "3932ee31041a06a1b25c10551b74b7e29edcbfbe6db277db8c88dee0eb7dd6fd"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1077.0/aosguard-darwin-arm64"
      sha256 "1e8b8957845e4f2d28b14af6f73d52189cafff5451ff9cb9afc2a85a393b761e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1077.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "5f242b5da1a642c4fd6d5d29f79144c770ed3c895e833bc5723cf4cdcfe3203c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1077.0/aos-linux-amd64"
      sha256 "2ac1e8fa6e248bbaccf880b3aa08a18290fa594f6afe920349faeb0b64a87e56"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1077.0/aoscompose-linux-amd64"
        sha256 "2ac1e8fa6e248bbaccf880b3aa08a18290fa594f6afe920349faeb0b64a87e56"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1077.0/aosguard-linux-amd64"
        sha256 "b570e17838a18291d91b43dbaaf26a242fcc2356210983ac52296d82c99b8c76"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1077.0/treehouse-linux-amd64"
        sha256 "e413ad55bf740e5144b1786aa817370b2b37b4fbe635363085179c4b78aa2ba4"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1077.0/aos-linux-arm64"
      sha256 "9dfa75be9656c06c19fe5b97388bfc901729e8900808fd0fe3e3d715aba63266"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1077.0/aoscompose-linux-arm64"
        sha256 "9dfa75be9656c06c19fe5b97388bfc901729e8900808fd0fe3e3d715aba63266"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1077.0/aosguard-linux-arm64"
        sha256 "158ffb01b6db890bb2bc876884901f81c4dabf1f324af5ed94345125bd45cd4e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1077.0/treehouse-linux-arm64"
        sha256 "c7929b88b711d847f45e6131d5aaa7e81542b303c4f6777b63e40ea6ac0367f0"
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
