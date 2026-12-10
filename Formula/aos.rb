class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.819.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.819.0/aos-darwin-arm64"
    sha256 "622d25f8c093d19f3be3e138afb5e44302353a58c1664d8ad6a7e2e06801134c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.819.0/aoscompose-darwin-arm64"
      sha256 "622d25f8c093d19f3be3e138afb5e44302353a58c1664d8ad6a7e2e06801134c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.819.0/aosguard-darwin-arm64"
      sha256 "b2e39686d016b2509a0041180eb437e040927e0bf26ebef6af678cfa68646ae2"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.819.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "828dba0d034a26ed0f14099ae452563bc00675b82d9401a0e764b16a3cfa0f79"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.819.0/aos-linux-amd64"
      sha256 "2f98203dbb49fc9c1a04fa6302f04fc12f27b8dc5363a9a5d75a3014a3b2635d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.819.0/aoscompose-linux-amd64"
        sha256 "2f98203dbb49fc9c1a04fa6302f04fc12f27b8dc5363a9a5d75a3014a3b2635d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.819.0/aosguard-linux-amd64"
        sha256 "c087eba3637b5784989dca3ac49498ede5e6ee13b4d2f72170f4325aa404d2a5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.819.0/treehouse-linux-amd64"
        sha256 "7a3ff36077add333d4f59688bc90c6e7a9fdf0615b1293f8df83ef335fc43942"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.819.0/aos-linux-arm64"
      sha256 "745d29fd489a878832d9aa843350e90958d855e3197f7148fc6594233875741f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.819.0/aoscompose-linux-arm64"
        sha256 "745d29fd489a878832d9aa843350e90958d855e3197f7148fc6594233875741f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.819.0/aosguard-linux-arm64"
        sha256 "37776c968d50c011dc1dcffef0b5d5298cf76250186e4c5668a8c45d82f498dd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.819.0/treehouse-linux-arm64"
        sha256 "49d9d1a2d063479bc8698ccc862fa2bdba7fd83fc6f0375fd9e2beb632f4073c"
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
