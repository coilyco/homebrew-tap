class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1188.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1188.0/aos-darwin-arm64"
    sha256 "4587797a7cc1f25c211dce5cae0e7d2e459e65df28d52b7db7d6818fb87843e7"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1188.0/aoscompose-darwin-arm64"
      sha256 "4587797a7cc1f25c211dce5cae0e7d2e459e65df28d52b7db7d6818fb87843e7"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1188.0/aosguard-darwin-arm64"
      sha256 "0940e67a2a70dd945ff2c849c4228280b2511973abc467551566d97bc5adefec"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1188.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "362e747836bc1ae38281b0bbd7c8927ed6b2a096fc95d4718a03927e1a93fac6"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1188.0/aos-linux-amd64"
      sha256 "a1e37a6b87f3501cd2f5152377a941e2d8f63fe5b474eaa3b636eac37b2e7521"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1188.0/aoscompose-linux-amd64"
        sha256 "a1e37a6b87f3501cd2f5152377a941e2d8f63fe5b474eaa3b636eac37b2e7521"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1188.0/aosguard-linux-amd64"
        sha256 "990ae012ea73555bfa38352b636e9db3087d57a54f7c87624e3994e66be917e1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1188.0/treehouse-linux-amd64"
        sha256 "2ba694c03ccfb3e15445c4325ee44323288084241eb52a0fefd79440dd79ab78"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1188.0/aos-linux-arm64"
      sha256 "c01ce933e299ffbdd837dc7f4ee2e3c101da1413f24c12fefdb37558bbfafcca"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1188.0/aoscompose-linux-arm64"
        sha256 "c01ce933e299ffbdd837dc7f4ee2e3c101da1413f24c12fefdb37558bbfafcca"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1188.0/aosguard-linux-arm64"
        sha256 "546579a28867d03fd3da60b365ef9b577a4cd6a919397c58eecea1cf80f1d932"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1188.0/treehouse-linux-arm64"
        sha256 "09a62f2e2008fa450868026af28d65559e0de91ae8b37fc94c62d0d7cd686927"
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
