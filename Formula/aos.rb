class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.775.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.775.0/aos-darwin-arm64"
    sha256 "6baf1d24ed05b7ff8779c8741860974cb8dc6acf9ee7e6a53f0ec0af50d8032a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.775.0/aoscompose-darwin-arm64"
      sha256 "6baf1d24ed05b7ff8779c8741860974cb8dc6acf9ee7e6a53f0ec0af50d8032a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.775.0/aosguard-darwin-arm64"
      sha256 "300ca532271ac8c4430f9d6e814e62234d4eed2c72205791ff9a22d0afbada0c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.775.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "1a350a9c5581532c4ceaf753e12d6ccc38cf212ea9164d3e4844d1484c3cd250"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.775.0/aos-linux-amd64"
      sha256 "6285705aceac176190f2129d36d002953287388a96c8c6704771c9e15b5f4143"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.775.0/aoscompose-linux-amd64"
        sha256 "6285705aceac176190f2129d36d002953287388a96c8c6704771c9e15b5f4143"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.775.0/aosguard-linux-amd64"
        sha256 "1141f80037588ac0e53a8a7be3d607c1ddc51354ef58efb718968ea6deb17865"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.775.0/treehouse-linux-amd64"
        sha256 "30806b673ad32a23791c524bd6a898df744054700eb539eff9916490f5e0c51e"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.775.0/aos-linux-arm64"
      sha256 "04383fa431d75be0ab965ad4c09bdfa8dc3efff8e42f1611ae7f35542857d001"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.775.0/aoscompose-linux-arm64"
        sha256 "04383fa431d75be0ab965ad4c09bdfa8dc3efff8e42f1611ae7f35542857d001"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.775.0/aosguard-linux-arm64"
        sha256 "017fc68819f66c2a79f189b047f3a2ddd0be894e70cbd12b268b80ea1e8caa2e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.775.0/treehouse-linux-arm64"
        sha256 "eb072d05a4cdf88cc51df5ab1a493a15973707e1384215f93790bac52eaa8027"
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
