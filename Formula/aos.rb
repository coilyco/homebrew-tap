class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.995.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.995.0/aos-darwin-arm64"
    sha256 "9c8db013a158e38535498dc35d64e7747b5bd573828bf1045f049bb09f14446a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.995.0/aoscompose-darwin-arm64"
      sha256 "9c8db013a158e38535498dc35d64e7747b5bd573828bf1045f049bb09f14446a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.995.0/aosguard-darwin-arm64"
      sha256 "0f142a4a51e48fecac296aa68aae935bc9758d24abc16004d9c092a07a95f64b"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.995.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "fc05c8f229b26b5a0fd87fd6d5fe43378c62982687adc85dd7c43faa7d9d9f06"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.995.0/aos-linux-amd64"
      sha256 "176e6d679828a126d70b5731e44dee15b6dd55bf39eb6b4904bf4a52925694ca"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.995.0/aoscompose-linux-amd64"
        sha256 "176e6d679828a126d70b5731e44dee15b6dd55bf39eb6b4904bf4a52925694ca"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.995.0/aosguard-linux-amd64"
        sha256 "0865a09b2b42457a06bc41a9d748d4cae61291e157c66ec9e34e400c1ec291d1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.995.0/treehouse-linux-amd64"
        sha256 "1ac7b122a491a9c603eaddc0ca791627c50a2ac74e13292bdbc541225ba8284b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.995.0/aos-linux-arm64"
      sha256 "486d3c9d5da8402818c2d541318177d1f81874bfe9bfec620b410cd2147daace"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.995.0/aoscompose-linux-arm64"
        sha256 "486d3c9d5da8402818c2d541318177d1f81874bfe9bfec620b410cd2147daace"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.995.0/aosguard-linux-arm64"
        sha256 "c150e4afc152c886228000fd0ff59f4e29a603686e151cc859dcfa1b8297ef4e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.995.0/treehouse-linux-arm64"
        sha256 "8161010c06a36fccb927e39df709e19cab8d3c786505d54d9fc46e83e8310748"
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
