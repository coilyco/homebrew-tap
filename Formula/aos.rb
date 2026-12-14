class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.861.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.861.0/aos-darwin-arm64"
    sha256 "042608eacc59408cdf45a25aa5c9daa4aa1d7b428998dfccc6464aea3ff49a15"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.861.0/aoscompose-darwin-arm64"
      sha256 "042608eacc59408cdf45a25aa5c9daa4aa1d7b428998dfccc6464aea3ff49a15"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.861.0/aosguard-darwin-arm64"
      sha256 "412fb41ff4418330e3579e7e2e73dbc13729d52e1d8db53fe104dcc85c792ca7"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.861.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4f40823438796e0b463d04bca29499ff408ae82e460ad684075ccdc830fdef54"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.861.0/aos-linux-amd64"
      sha256 "b61b674133575a2381adf2d6a241ee0d28600ddb02e5e266bd07abbb633c554b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.861.0/aoscompose-linux-amd64"
        sha256 "b61b674133575a2381adf2d6a241ee0d28600ddb02e5e266bd07abbb633c554b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.861.0/aosguard-linux-amd64"
        sha256 "362084477ea0d88cd2c0c45d034986721272dae067ba9139a03c3bd07d1e3be0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.861.0/treehouse-linux-amd64"
        sha256 "c180817ad2577db701eeb702fe72ce3495caf8710bcaedd9f80d5cea2b7b97aa"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.861.0/aos-linux-arm64"
      sha256 "d6c2d90c123a0c54d84c5218873f68e11803ae977921a8a931fdb462f75df91a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.861.0/aoscompose-linux-arm64"
        sha256 "d6c2d90c123a0c54d84c5218873f68e11803ae977921a8a931fdb462f75df91a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.861.0/aosguard-linux-arm64"
        sha256 "522f50b33f97a9688f806d70aa19aee5f1524db58d964bf04c345ac3623ea9d7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.861.0/treehouse-linux-arm64"
        sha256 "699d59702340fc8d6b46da76167d76c9183a188dce57999daa998dfc098a7ba2"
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
