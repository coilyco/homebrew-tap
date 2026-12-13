class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.831.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.831.0/aos-darwin-arm64"
    sha256 "456f4675248de0a65e08930db42f6834e29021fa7dc5a2befe1ecc7d55a1d4dc"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.831.0/aoscompose-darwin-arm64"
      sha256 "456f4675248de0a65e08930db42f6834e29021fa7dc5a2befe1ecc7d55a1d4dc"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.831.0/aosguard-darwin-arm64"
      sha256 "fe9f5c308ca587347bfdfb53593e8d98d4ce2fa2d5384718bf5bbd55189c2d12"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.831.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d10c890188b8d5cc1e30e17fc15662f7a9483fb126d9d0f1d3712ddd02f2ab7c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.831.0/aos-linux-amd64"
      sha256 "fffe690cda9f2e4b19bbde6b20db79d54c422b70e7089a7e3ea03ec4ccc187a4"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.831.0/aoscompose-linux-amd64"
        sha256 "fffe690cda9f2e4b19bbde6b20db79d54c422b70e7089a7e3ea03ec4ccc187a4"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.831.0/aosguard-linux-amd64"
        sha256 "31a2dd393e0a8b46001c019204686eba76c931aff5b78de51486d9857af6b3a7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.831.0/treehouse-linux-amd64"
        sha256 "bb7bd85d280858e2939d25f5e8878c186cf5ef6267028839b3c850366fb3af5d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.831.0/aos-linux-arm64"
      sha256 "668e2b6a49b0bdc52812db2820582fbba7a3de002c58c38d8a517e4712462cbe"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.831.0/aoscompose-linux-arm64"
        sha256 "668e2b6a49b0bdc52812db2820582fbba7a3de002c58c38d8a517e4712462cbe"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.831.0/aosguard-linux-arm64"
        sha256 "b37ebe2f7eb5a99a2b9c1352794c3febd97f8f93e670f6d8be371d457752798d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.831.0/treehouse-linux-arm64"
        sha256 "c73e19724f1ed2f833679ce16edd94413e846240ee92f2fea49ace0f32312caf"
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
