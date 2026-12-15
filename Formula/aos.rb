class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.942.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.942.0/aos-darwin-arm64"
    sha256 "daf8bafd5f68c6b4dbdafdf77c2f9f38257578c69db90abcaddd9eec48026b90"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.942.0/aoscompose-darwin-arm64"
      sha256 "daf8bafd5f68c6b4dbdafdf77c2f9f38257578c69db90abcaddd9eec48026b90"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.942.0/aosguard-darwin-arm64"
      sha256 "d96ee9927ebf9f130b6d25da9f916be5e3aba69b39d4c6e434b16bdef16ebe9e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.942.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "2d57e6935f156f3e8d859c41995994838d34ee88b688b0a04e49b529bbfae532"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.942.0/aos-linux-amd64"
      sha256 "2f7b227662940c4da915d2ef61819aa4b9e23d35ad39ec917bdbc52bf6ff9c3c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.942.0/aoscompose-linux-amd64"
        sha256 "2f7b227662940c4da915d2ef61819aa4b9e23d35ad39ec917bdbc52bf6ff9c3c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.942.0/aosguard-linux-amd64"
        sha256 "519db2347136b14e57d112b1bb99fdd64a0d73bea032f997b250b84f31cc000d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.942.0/treehouse-linux-amd64"
        sha256 "9c5b6cf50b1151706f261e8e7d601ba977611d3de234bb7caf22ae18c1a5d9fd"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.942.0/aos-linux-arm64"
      sha256 "be1300c09d90bc62409c58089a625667a6e5f296b152fb61430e44d8e5faaef1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.942.0/aoscompose-linux-arm64"
        sha256 "be1300c09d90bc62409c58089a625667a6e5f296b152fb61430e44d8e5faaef1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.942.0/aosguard-linux-arm64"
        sha256 "99ef041332480630a812ca274a17fe82e26e825769bb7009ba66414c81bd7e55"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.942.0/treehouse-linux-arm64"
        sha256 "5038c26a2ec2c3d61d676fce0ea73ffdf9e3cba979d549444c5b4b0b53a2d78e"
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
