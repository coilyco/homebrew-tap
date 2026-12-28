class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1143.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1143.0/aos-darwin-arm64"
    sha256 "adeec5a4e8f93bb82c5550a24171bf099c2770138eab90859b5af300765a4d66"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1143.0/aoscompose-darwin-arm64"
      sha256 "adeec5a4e8f93bb82c5550a24171bf099c2770138eab90859b5af300765a4d66"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1143.0/aosguard-darwin-arm64"
      sha256 "fdf819f9f56b0bc1d61f07f31c8297fdab8e23de69af6434f22e3cd128b14df4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1143.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "cd5f7e4b868a989a6f13be7bab7f95bd99e63e5fd9fcf684ea5e117504bd9624"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1143.0/aos-linux-amd64"
      sha256 "1a88d2c49edaa56cd4b179327a3a25244edae39ab396858cbd4fb6c2d732ec2d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1143.0/aoscompose-linux-amd64"
        sha256 "1a88d2c49edaa56cd4b179327a3a25244edae39ab396858cbd4fb6c2d732ec2d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1143.0/aosguard-linux-amd64"
        sha256 "b7af48396d17d5364701767776772ae0e9bb3ee4249ebfd0e2d16270819a331a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1143.0/treehouse-linux-amd64"
        sha256 "9ee7b1cd0da4caa8c448596e48422c12757c78acce6877de2ccb6157e3f2665c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1143.0/aos-linux-arm64"
      sha256 "a7e77a18e2fd3bf51dc7755848c84ab8f5d9169ffbfcb4e150c01d24f8386223"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1143.0/aoscompose-linux-arm64"
        sha256 "a7e77a18e2fd3bf51dc7755848c84ab8f5d9169ffbfcb4e150c01d24f8386223"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1143.0/aosguard-linux-arm64"
        sha256 "3e7eb0fbd493c37e56258f8786d59f375c0d03593688021d3e7075eae2d4f3e3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1143.0/treehouse-linux-arm64"
        sha256 "3b96e1f4580a81180656b1595dde95cfd6fa6d4ad4b7c42087fdc54275b9e66d"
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
