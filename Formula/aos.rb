class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.891.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.891.0/aos-darwin-arm64"
    sha256 "23d853b719360ffd83bba94ef994f365b68af210a0c67c115766af3785fd9db9"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.891.0/aoscompose-darwin-arm64"
      sha256 "23d853b719360ffd83bba94ef994f365b68af210a0c67c115766af3785fd9db9"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.891.0/aosguard-darwin-arm64"
      sha256 "60596896dd4f08165bef63f8cc8f3eb7df0063585f1ff2fbfe6b1284992bc639"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.891.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "654749aa2afbf5d2c719d3b58c580b67d7d50ecac04f49dea730049b47d85009"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.891.0/aos-linux-amd64"
      sha256 "b8c00534c8e6698a95b05a5b897bdf8a1e07a08f78ace1f8ee9bf41de7e3c603"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.891.0/aoscompose-linux-amd64"
        sha256 "b8c00534c8e6698a95b05a5b897bdf8a1e07a08f78ace1f8ee9bf41de7e3c603"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.891.0/aosguard-linux-amd64"
        sha256 "3d819805bfaeecb81d06c0cf4271398973b755c49e39eb13a61c1226ed0521e1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.891.0/treehouse-linux-amd64"
        sha256 "95ccd8d83c911f69b2f374632e523d5c0481c24657571a2f2ac1025548872070"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.891.0/aos-linux-arm64"
      sha256 "f79579c36dac9aad790b0ee0f59b423ba9d689b82b4b87325566b3500440a0f4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.891.0/aoscompose-linux-arm64"
        sha256 "f79579c36dac9aad790b0ee0f59b423ba9d689b82b4b87325566b3500440a0f4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.891.0/aosguard-linux-arm64"
        sha256 "7df7bf222fccc971eb60bc53001b670510c8eac38ff1af7d510d7cb9518dd402"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.891.0/treehouse-linux-arm64"
        sha256 "8d494a95b3ffdf227afc47c74b39d0062ac2dbceb0a5452d36a21c48ca37e88e"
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
