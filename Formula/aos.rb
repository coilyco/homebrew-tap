class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1168.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1168.0/aos-darwin-arm64"
    sha256 "bd6b7bc17a4692a5fc275082352c3d99d02a651b630a49673259e03338449464"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1168.0/aoscompose-darwin-arm64"
      sha256 "bd6b7bc17a4692a5fc275082352c3d99d02a651b630a49673259e03338449464"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1168.0/aosguard-darwin-arm64"
      sha256 "a4537bfa44a4a743f7ff92515840e40bcdbe2ea8fdc5927a4ee86381a8698a91"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1168.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4f67c0b1befc36fbafbc19dccbf04d9f14beebd53b572ce38b3d7745efad224c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1168.0/aos-linux-amd64"
      sha256 "ee9ff2ec2abb43efe6bbae24267aafb52810835384357b3375ac9cd4f30cc158"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1168.0/aoscompose-linux-amd64"
        sha256 "ee9ff2ec2abb43efe6bbae24267aafb52810835384357b3375ac9cd4f30cc158"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1168.0/aosguard-linux-amd64"
        sha256 "88afeff2560307022652c1d37786581b3860fd8764f1b56c3462dc78281bfbcb"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1168.0/treehouse-linux-amd64"
        sha256 "37e1d245b00cc76f649879c1655a45832cd121d206ec04e7947d8497ad6a6531"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1168.0/aos-linux-arm64"
      sha256 "265ea8d34f6b53b8554ff2ed0fe135d0aad5ff6e195f72945cdeb574a6dae822"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1168.0/aoscompose-linux-arm64"
        sha256 "265ea8d34f6b53b8554ff2ed0fe135d0aad5ff6e195f72945cdeb574a6dae822"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1168.0/aosguard-linux-arm64"
        sha256 "1ebf63df4ff5d8f4f092c592a8ccf11b5f1195422cca0c0335d69fcb8e60f49b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1168.0/treehouse-linux-arm64"
        sha256 "8c0c6b852b467af805d261e7cc8964abe962772f8146376628de762a1b489ec9"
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
