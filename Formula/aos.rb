class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1135.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1135.0/aos-darwin-arm64"
    sha256 "4b5340e4b24abc23361718759ed3234d732fd45b6dbc28e18b75d01e347502cc"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1135.0/aoscompose-darwin-arm64"
      sha256 "4b5340e4b24abc23361718759ed3234d732fd45b6dbc28e18b75d01e347502cc"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1135.0/aosguard-darwin-arm64"
      sha256 "65d86f7df60d9cf529711ec6ecaf5a62f7f2fda06940b0e386ca61fe82c0d600"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1135.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4861a807b33b88ffc037790711d4e0fa304f10e290796195446f24b4b17b30bf"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1135.0/aos-linux-amd64"
      sha256 "94d10cffca3f306153b8e5f229c1deda58ec36692a8ec21bce1f4d49f75bf6d6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1135.0/aoscompose-linux-amd64"
        sha256 "94d10cffca3f306153b8e5f229c1deda58ec36692a8ec21bce1f4d49f75bf6d6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1135.0/aosguard-linux-amd64"
        sha256 "7802b83361cb466ca7682497530ba23e180d5a5f6b62b7bb2b1371a6589430e7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1135.0/treehouse-linux-amd64"
        sha256 "c3cc5edc79bc3e35af1af0010b49dbbfc38e00cb2485a711b12436d523e0f54c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1135.0/aos-linux-arm64"
      sha256 "c4b7ea9c9a5bbf735f2fb2ebb9c12ceae17dea774c032a719a3f2d2335bf3201"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1135.0/aoscompose-linux-arm64"
        sha256 "c4b7ea9c9a5bbf735f2fb2ebb9c12ceae17dea774c032a719a3f2d2335bf3201"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1135.0/aosguard-linux-arm64"
        sha256 "f28c0355bc7a6036d14226f0833a9b3c535e886996989b1de2f2304ce72cabc1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1135.0/treehouse-linux-arm64"
        sha256 "dab81651ed818850888bf02d722dd862bc1a0ad127291e57b731d185ac175705"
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
