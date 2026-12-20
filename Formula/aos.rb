class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1046.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1046.0/aos-darwin-arm64"
    sha256 "5b7ec187f6e5c8009c9e05ffb5e375e941cf293fb2487296f246408e20511fc2"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1046.0/aoscompose-darwin-arm64"
      sha256 "5b7ec187f6e5c8009c9e05ffb5e375e941cf293fb2487296f246408e20511fc2"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1046.0/aosguard-darwin-arm64"
      sha256 "ee753648fb971cac3fec5f6acfa8f822e6292f1a014889163c9e1c141a30e8e8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1046.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "261d1eff89a9d817f1312af9c9c3c6d1f961babbbc63253a88c1e803fc1d444c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1046.0/aos-linux-amd64"
      sha256 "3e1f211df226b5067c2ff2687246ad45c850d6a8b619f9a1097d8d2efa54bf9e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1046.0/aoscompose-linux-amd64"
        sha256 "3e1f211df226b5067c2ff2687246ad45c850d6a8b619f9a1097d8d2efa54bf9e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1046.0/aosguard-linux-amd64"
        sha256 "5fa544c312f2d496643fd2ab851b4bbb27abae8ce4b0533b50a39c03c6b86684"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1046.0/treehouse-linux-amd64"
        sha256 "efe8bd776ab24e7fe030e7875ae4c1af08dacbc6a01332b18e172332851fc325"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1046.0/aos-linux-arm64"
      sha256 "b91c6930142ec66466ff81e68462b60b64cd4c837a6042df454bbe904a74c292"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1046.0/aoscompose-linux-arm64"
        sha256 "b91c6930142ec66466ff81e68462b60b64cd4c837a6042df454bbe904a74c292"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1046.0/aosguard-linux-arm64"
        sha256 "ebe4dd1af071eb572f19557231972b3af7fd09c6d5a61f7f58a8a1946202cba0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1046.0/treehouse-linux-arm64"
        sha256 "563e0dac84c9fb8613a2d60228ed8c38ded43bb7e3d758e627ef0c282c78c602"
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
