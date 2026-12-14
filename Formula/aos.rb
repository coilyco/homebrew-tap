class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.897.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.897.0/aos-darwin-arm64"
    sha256 "7193060b3e970934881ee8ee62c6158abd36156e2fe9fb12979aa68bb67e123c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.897.0/aoscompose-darwin-arm64"
      sha256 "7193060b3e970934881ee8ee62c6158abd36156e2fe9fb12979aa68bb67e123c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.897.0/aosguard-darwin-arm64"
      sha256 "3521fad24b9056e8b9d9fb839f8ba6d76f31e1dc03d0e565bbebf0dc740e775e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.897.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "807869d699b7bd96f961eb8ae4730c88edf527186ad6ebd179177263353f0bec"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.897.0/aos-linux-amd64"
      sha256 "b787a24604325be0f98a76e356c2745c87a4901a3a0a036dbc63e66fd48aec71"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.897.0/aoscompose-linux-amd64"
        sha256 "b787a24604325be0f98a76e356c2745c87a4901a3a0a036dbc63e66fd48aec71"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.897.0/aosguard-linux-amd64"
        sha256 "4b915c94bd9ba8f4de91337d162649e3842107ae9cdb097a2c3c33619bee2293"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.897.0/treehouse-linux-amd64"
        sha256 "a5e5c075dbb8b47fb3cd55001020f71605eb105c5120b83d982d1f6565d41aaf"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.897.0/aos-linux-arm64"
      sha256 "4745c20c8dad431810bb1cec34b836bf83871852af6bbadf6787aa10943cf159"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.897.0/aoscompose-linux-arm64"
        sha256 "4745c20c8dad431810bb1cec34b836bf83871852af6bbadf6787aa10943cf159"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.897.0/aosguard-linux-arm64"
        sha256 "6102bc1cc1d17d12da8a96125891d56c0e9a71bfb673e0815e5e9d2d03c574aa"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.897.0/treehouse-linux-arm64"
        sha256 "425e58737c06ef4b329b90c884642df7cf90b718b98a0bb97f26fc58738275f6"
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
