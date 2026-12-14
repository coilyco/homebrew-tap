class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.867.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.867.0/aos-darwin-arm64"
    sha256 "4ee632a9e494c2bb440bfe03f1a8c0d076820b87d2bf75743a97707ce7799c6a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.867.0/aoscompose-darwin-arm64"
      sha256 "4ee632a9e494c2bb440bfe03f1a8c0d076820b87d2bf75743a97707ce7799c6a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.867.0/aosguard-darwin-arm64"
      sha256 "87c8061bd7efc3d3aa1f7f77795eaef576790a9122ae55d2d708b48938115bac"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.867.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "701e3110f360f8dca03cdf6648f66cede66e2fa6d3478ae782281e73e18d0059"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.867.0/aos-linux-amd64"
      sha256 "a2ca838751b761418fec2f543afd872226f18084efe327e5b79add800a7643b0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.867.0/aoscompose-linux-amd64"
        sha256 "a2ca838751b761418fec2f543afd872226f18084efe327e5b79add800a7643b0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.867.0/aosguard-linux-amd64"
        sha256 "7bad91061396185ca2fec3679f22eed08f28d7b9610391a5a8017469c7a72ef1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.867.0/treehouse-linux-amd64"
        sha256 "607e4bc1686695e2d369b26db9f7d0944f947d27a9109793b8ae4cdd5dfe8bcb"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.867.0/aos-linux-arm64"
      sha256 "0689b0af0cc603db7406db9b7512b38d491a5007000e2536b001a739ec3a5692"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.867.0/aoscompose-linux-arm64"
        sha256 "0689b0af0cc603db7406db9b7512b38d491a5007000e2536b001a739ec3a5692"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.867.0/aosguard-linux-arm64"
        sha256 "3d4eeb3a5688bb380695b2d5e530a8a34e11d3553c1c54a11a1eba74dcf654da"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.867.0/treehouse-linux-arm64"
        sha256 "b817ceda4286cdc4d66f3488d543fb652adc1048adb335485373d5545f3be18f"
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
