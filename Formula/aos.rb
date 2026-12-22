class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1062.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1062.0/aos-darwin-arm64"
    sha256 "ebcaa16ca7dc562133bdae833ec5d966af8bcb0d32cb3ee4b1d592b41c33519f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1062.0/aoscompose-darwin-arm64"
      sha256 "ebcaa16ca7dc562133bdae833ec5d966af8bcb0d32cb3ee4b1d592b41c33519f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1062.0/aosguard-darwin-arm64"
      sha256 "68d7108b36dd18ec4093fa4954a095f7e513fc003aaa911cf3b5dde0137ef3f2"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1062.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4e83311bbaf1b8e3d1074cdc57c36e07db1ad4b2ab03263a52f053a9a8f84aa6"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1062.0/aos-linux-amd64"
      sha256 "5e2589a3235759b9cb68caa5e44bf5e48452056a159e4845cd96e6fe3af819fc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1062.0/aoscompose-linux-amd64"
        sha256 "5e2589a3235759b9cb68caa5e44bf5e48452056a159e4845cd96e6fe3af819fc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1062.0/aosguard-linux-amd64"
        sha256 "a374eaad1e69a1512bf6e1dd5fa5e6d3c8cdbb2fc8c1873e0fd988ac4016dba8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1062.0/treehouse-linux-amd64"
        sha256 "7721a96edad6ddb959703bd9973171250716e19b29ef20b73577e209e46def8b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1062.0/aos-linux-arm64"
      sha256 "020bcce5de255462d8a3a5c57147a1ecf21111544ef5abb6424b6657321cacba"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1062.0/aoscompose-linux-arm64"
        sha256 "020bcce5de255462d8a3a5c57147a1ecf21111544ef5abb6424b6657321cacba"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1062.0/aosguard-linux-arm64"
        sha256 "57d0249d9f3a8ce2cc1706e79939c76bc57eac728fba2057e751c3f449bba84c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1062.0/treehouse-linux-arm64"
        sha256 "e06b1fec39117a99b866e764220b92a790586f8dd331a8fd97a89578cb4eb95a"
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
