class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1018.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1018.0/aos-darwin-arm64"
    sha256 "43dc23f2c1c1b6e255ebb572c783bee14a7577d5ea7029982f650c4ad1710dcb"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1018.0/aoscompose-darwin-arm64"
      sha256 "43dc23f2c1c1b6e255ebb572c783bee14a7577d5ea7029982f650c4ad1710dcb"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1018.0/aosguard-darwin-arm64"
      sha256 "ce537dfebb9b4bffdc2f1615136e544c5593ebc9e63e7658ced2b41c98aac056"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1018.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "416fba4df4591bb3273e85c861aab56c5510a9794552c686627b3013ed380db5"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1018.0/aos-linux-amd64"
      sha256 "de6f1ed93a2e1422f5c0f7cf0d3da350f46b4093975fc0beb1b220507fa7906a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1018.0/aoscompose-linux-amd64"
        sha256 "de6f1ed93a2e1422f5c0f7cf0d3da350f46b4093975fc0beb1b220507fa7906a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1018.0/aosguard-linux-amd64"
        sha256 "d5a5a9e03c1c4c4e00506253758e9dd2ec17b8f29fbb6c91a04c636af7e4590c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1018.0/treehouse-linux-amd64"
        sha256 "255c23dafe1ac8209641e7b671a35c8a3baa3336fb2dfd9d26b7e5dacb8c1515"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1018.0/aos-linux-arm64"
      sha256 "e1ca62370c562d68144ab8a598b4fc76a68cf52808ea321099f17a0e2388f2c9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1018.0/aoscompose-linux-arm64"
        sha256 "e1ca62370c562d68144ab8a598b4fc76a68cf52808ea321099f17a0e2388f2c9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1018.0/aosguard-linux-arm64"
        sha256 "163b4797f02c16a79cb304d50007e0c8200741f879ecfee15cec7ce041ef8727"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1018.0/treehouse-linux-arm64"
        sha256 "645126887cd56c024d36fa868ccd83355a7dd99ad73244d05547ad49ac62816f"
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
