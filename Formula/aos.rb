class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1148.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1148.0/aos-darwin-arm64"
    sha256 "b96f0acc3f7b760c1863a67c7ea223cf120e74bc89c0a0cdebfca31f1560523a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1148.0/aoscompose-darwin-arm64"
      sha256 "b96f0acc3f7b760c1863a67c7ea223cf120e74bc89c0a0cdebfca31f1560523a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1148.0/aosguard-darwin-arm64"
      sha256 "595871c8780d881e3eaaa672ef31b30da6d186905d148c87ce7bcf09f7e62218"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1148.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "5d784ba13886acf3ef4b6068e0aac0a97ccb2a0c3e4a7bd8e1877d897bde7990"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1148.0/aos-linux-amd64"
      sha256 "630213d91a1a4978d7875179176745f35eb6c70a4ca2168417b6082fa4b2642e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1148.0/aoscompose-linux-amd64"
        sha256 "630213d91a1a4978d7875179176745f35eb6c70a4ca2168417b6082fa4b2642e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1148.0/aosguard-linux-amd64"
        sha256 "b399b23f9e94c391f32e5a4fac347690f3213449ba23205b237fe5b8298c491e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1148.0/treehouse-linux-amd64"
        sha256 "3bd962b45a84eba6169c63ef5c6cb9ffc6b4634ca5273d3d42fe474fda34667b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1148.0/aos-linux-arm64"
      sha256 "8b5f27a6f7617ece9fd8a1bbf7bd7533ce536ff78c6e16541761663bc0ead361"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1148.0/aoscompose-linux-arm64"
        sha256 "8b5f27a6f7617ece9fd8a1bbf7bd7533ce536ff78c6e16541761663bc0ead361"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1148.0/aosguard-linux-arm64"
        sha256 "be5d5ae5f8d3466fc277f460dc57533c2130bcf129a18052869fcbf11169c558"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1148.0/treehouse-linux-arm64"
        sha256 "68815f0d4f86b30379c4915660da62a52e3436e912b7d29ee152026ab6ad4867"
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
