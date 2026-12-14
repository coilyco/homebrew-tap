class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.847.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.847.0/aos-darwin-arm64"
    sha256 "45f32e8bfbf09eea3911559a1d5aa5e2c021b79011cae789d61818f86d4aa149"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.847.0/aoscompose-darwin-arm64"
      sha256 "45f32e8bfbf09eea3911559a1d5aa5e2c021b79011cae789d61818f86d4aa149"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.847.0/aosguard-darwin-arm64"
      sha256 "9897f290fdcd7128438984480ed1a199fa0e5cbe52745161155673cf62b3a9fa"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.847.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "641b141b4794f41fe3cb1e2dc8bf07589b86b91766abfb4732ab9b06d9966b38"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.847.0/aos-linux-amd64"
      sha256 "2e0ccad1950789d5e6ca864c92ba451c821644df143933c4ee460fc206e3398f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.847.0/aoscompose-linux-amd64"
        sha256 "2e0ccad1950789d5e6ca864c92ba451c821644df143933c4ee460fc206e3398f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.847.0/aosguard-linux-amd64"
        sha256 "d0a7dc65ebadac71de9f6df96823fdb96c535c5a4ad2e39a926fc6360223e510"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.847.0/treehouse-linux-amd64"
        sha256 "b95d12a7abcd69a8c1be9be2021720f7a0c2f02af2bff03e21c027cb796d9da1"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.847.0/aos-linux-arm64"
      sha256 "b268dc38be51e3943d339841cd3d4ad6909a4a5be937545ecc16799e36e40088"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.847.0/aoscompose-linux-arm64"
        sha256 "b268dc38be51e3943d339841cd3d4ad6909a4a5be937545ecc16799e36e40088"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.847.0/aosguard-linux-arm64"
        sha256 "6be03ab960193147c83919489f76d4da0d27a4ee02d08726f0c4646c810aaae5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.847.0/treehouse-linux-arm64"
        sha256 "6ce2dedaab8ab4aa54426c4c76bb703aae5d707a1a72ee08e1facb4314fc61bf"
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
