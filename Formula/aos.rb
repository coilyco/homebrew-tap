class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1051.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1051.0/aos-darwin-arm64"
    sha256 "0cdc49b4eafb7eeb846f3220757ac65177427523b35b6821910be4e25d34512a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1051.0/aoscompose-darwin-arm64"
      sha256 "0cdc49b4eafb7eeb846f3220757ac65177427523b35b6821910be4e25d34512a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1051.0/aosguard-darwin-arm64"
      sha256 "ed591d3b9a59c52870b7f37a5cf86768621d30a3d1fe07f28d33f1f2f6f95917"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1051.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e4bda80b7818d1d0d75c1d0c72a0b6ff076e7dd5d0a1ee8f057237a170e704c2"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1051.0/aos-linux-amd64"
      sha256 "5b58c1f1a7f1bd993eb0f800e691abc57d9bd6bbdc3c8fce31d4d031b2fb3421"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1051.0/aoscompose-linux-amd64"
        sha256 "5b58c1f1a7f1bd993eb0f800e691abc57d9bd6bbdc3c8fce31d4d031b2fb3421"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1051.0/aosguard-linux-amd64"
        sha256 "58912329558ad44318af367657ff2fffd7dfff1ac76fa0fd899a08a58527d241"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1051.0/treehouse-linux-amd64"
        sha256 "e6139e0edc293df4e4d3c8b170db20a79a59e2c6fa2e9407493a00a65e8dfefa"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1051.0/aos-linux-arm64"
      sha256 "0e7e8986b28ff91e2038c25f0ec05b401d60161ed78d7c3aebabb99345d09ef0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1051.0/aoscompose-linux-arm64"
        sha256 "0e7e8986b28ff91e2038c25f0ec05b401d60161ed78d7c3aebabb99345d09ef0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1051.0/aosguard-linux-arm64"
        sha256 "520acc76d9ad4abee40d2f2fe903529ec745e0f35459fbe921d99f3fd8bccf35"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1051.0/treehouse-linux-arm64"
        sha256 "65cb6b1723c3adac1a8d018e188ad8f2b1e9f3e0ea465515f0034007b7d2c380"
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
