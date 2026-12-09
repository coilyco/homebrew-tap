class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.799.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.799.0/aos-darwin-arm64"
    sha256 "0dafbf90166a8d276c2ef360a50eb2ccbcff956220fe76f6ccbf4995370992fd"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.799.0/aoscompose-darwin-arm64"
      sha256 "0dafbf90166a8d276c2ef360a50eb2ccbcff956220fe76f6ccbf4995370992fd"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.799.0/aosguard-darwin-arm64"
      sha256 "e64d3a762e9af101ab321f597a61173edb2d191d0d5722a915728848cfc15da6"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.799.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "754fa09ac9c59f0b955fa894a278586d16dcfbc5f123d475c78562d60d7982c4"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.799.0/aos-linux-amd64"
      sha256 "a7896a0c316ce1708c63420255a5deb72312ca1b427d0e5ac120f616e8591b0c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.799.0/aoscompose-linux-amd64"
        sha256 "a7896a0c316ce1708c63420255a5deb72312ca1b427d0e5ac120f616e8591b0c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.799.0/aosguard-linux-amd64"
        sha256 "918a7867fd7f822797ad1fdc4a67e4c5a541c5e8c288de65ad255f639ff205a9"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.799.0/treehouse-linux-amd64"
        sha256 "3766b3fcfde1b9475c0ce3ee5699cd30feb6a30636bdfcd718bba18c29cf2cac"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.799.0/aos-linux-arm64"
      sha256 "0171e822049a3eff4372fae757b6e8a69fced4a2af8d21d535dbb7ef19f52f6b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.799.0/aoscompose-linux-arm64"
        sha256 "0171e822049a3eff4372fae757b6e8a69fced4a2af8d21d535dbb7ef19f52f6b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.799.0/aosguard-linux-arm64"
        sha256 "8d060daa914c0e90f662c71b97cfde4e77f38812e57f8da7ebb5c15c8593eecb"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.799.0/treehouse-linux-arm64"
        sha256 "1d9e2bc639dcc7e90de861d041213637c8cbb7fc0e54ade36603c81bf77534e4"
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
