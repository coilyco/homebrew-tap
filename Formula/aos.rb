class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1178.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1178.0/aos-darwin-arm64"
    sha256 "2e716515b3ffdcebf24d73092d0b16db1632dc13e2f9a6d2b0da5cee3f44ea9a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1178.0/aoscompose-darwin-arm64"
      sha256 "2e716515b3ffdcebf24d73092d0b16db1632dc13e2f9a6d2b0da5cee3f44ea9a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1178.0/aosguard-darwin-arm64"
      sha256 "d44583a9874d1d6fc72e6980716743b5b9d83d9d56f83b6c9139b1f84d7f9c8d"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1178.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "6b3da82de3759a5eb59a337fd30814864749b13d449d3dd3b6448d1e54bc3151"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1178.0/aos-linux-amd64"
      sha256 "af58fb8a36a18058ab53e07f98d34fcff1f127ba16c8f76c1e046fc6780e516d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1178.0/aoscompose-linux-amd64"
        sha256 "af58fb8a36a18058ab53e07f98d34fcff1f127ba16c8f76c1e046fc6780e516d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1178.0/aosguard-linux-amd64"
        sha256 "a80735fe4d7db4c3417f6b68939c17ec11113aefce2d02e4b6858e3632d18526"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1178.0/treehouse-linux-amd64"
        sha256 "6822741f0f448f543b424e421f778903652be8a253e3f03355c44c65b6624f10"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1178.0/aos-linux-arm64"
      sha256 "7c635052d12dcc10935a53fe44c736b10816289abd66afef233e317f58dd399c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1178.0/aoscompose-linux-arm64"
        sha256 "7c635052d12dcc10935a53fe44c736b10816289abd66afef233e317f58dd399c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1178.0/aosguard-linux-arm64"
        sha256 "108fe0e081a3fb1c8dfa578ebf6074b06be15f50fdf08020c38216ca3988000e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1178.0/treehouse-linux-arm64"
        sha256 "bca868f0da2f03675778cf083fb2b238ce310c4ba0c384a27617ac2d291627de"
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
