class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1120.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1120.0/aos-darwin-arm64"
    sha256 "5b12d91f07461b379f83a5a6010320b1042e4da1a2406703c0f12bb6aed807bc"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1120.0/aoscompose-darwin-arm64"
      sha256 "5b12d91f07461b379f83a5a6010320b1042e4da1a2406703c0f12bb6aed807bc"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1120.0/aosguard-darwin-arm64"
      sha256 "29ec44e687ed92a6734302c24b9758c7026ed978747d6a66c64915699f9097a1"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1120.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f682aa327d45c38acaddf13647a4bdcea190e97ce424eee7a73f5c6669cd487d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1120.0/aos-linux-amd64"
      sha256 "51a3ba7c9e4850cc4a20ba0036077243eb5e2cf07cf27804d37daddbfb7a7080"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1120.0/aoscompose-linux-amd64"
        sha256 "51a3ba7c9e4850cc4a20ba0036077243eb5e2cf07cf27804d37daddbfb7a7080"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1120.0/aosguard-linux-amd64"
        sha256 "fcc52ae4973f4a0605836ea9eaf45f4397469d74e48cbc5e0fef47ea25e9eb41"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1120.0/treehouse-linux-amd64"
        sha256 "9c5e5e2f62608a11e6fb7dbeed84325aa70551d98044804c91665fb35f12d50b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1120.0/aos-linux-arm64"
      sha256 "c42d39d3c9d5ae5b1fa9b6c64220c7d541e99281e58fbd0aa996f3ca0e13c7b5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1120.0/aoscompose-linux-arm64"
        sha256 "c42d39d3c9d5ae5b1fa9b6c64220c7d541e99281e58fbd0aa996f3ca0e13c7b5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1120.0/aosguard-linux-arm64"
        sha256 "59001e9d6f2f59476f55d3fe6b160808d8bef23f3a31aa568c00f3721f41f406"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1120.0/treehouse-linux-arm64"
        sha256 "504c0043c54599d5b2a0a658c2b378b8b2b0caf8d93f8c50c3acf189f238ad5a"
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
