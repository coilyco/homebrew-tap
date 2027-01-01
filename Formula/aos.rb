class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1195.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1195.0/aos-darwin-arm64"
    sha256 "be90ddd24961fee4057cce11337f8e8798248dc266730819f9c1bcbcb98b61ab"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1195.0/aoscompose-darwin-arm64"
      sha256 "be90ddd24961fee4057cce11337f8e8798248dc266730819f9c1bcbcb98b61ab"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1195.0/aosguard-darwin-arm64"
      sha256 "5a0642389691dcdcbb559f88db4a38528e045fbf3d0a15bc5be81870b29f0b46"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1195.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d186e9b66c430ca88ad47e6db6f62f5bd224b1f17352008109295da7ad98985c"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1195.0/aos-linux-amd64"
      sha256 "7a408a9f03ed1ac49112c40b7cfae0efe8b70a5d1c0d053bb8984c6ec920e839"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1195.0/aoscompose-linux-amd64"
        sha256 "7a408a9f03ed1ac49112c40b7cfae0efe8b70a5d1c0d053bb8984c6ec920e839"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1195.0/aosguard-linux-amd64"
        sha256 "a06d9244feb0955392bca2c86a15d9647c27f60ff3cb813971f5ff7781b0cdc8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1195.0/treehouse-linux-amd64"
        sha256 "dbcddde656d521d6082b69d188b65ebb165e34069fe645ee41a9e30bc760d172"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1195.0/aos-linux-arm64"
      sha256 "8fca6f6a0f350a75ffd31e7f0ce9426279a6648637ee87ed5675930f6d0bff39"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1195.0/aoscompose-linux-arm64"
        sha256 "8fca6f6a0f350a75ffd31e7f0ce9426279a6648637ee87ed5675930f6d0bff39"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1195.0/aosguard-linux-arm64"
        sha256 "7a5a8be3ebb9c261b57c42d94acd7503e415b49d34c87100141548b810a8b02e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1195.0/treehouse-linux-arm64"
        sha256 "17410544a31edd745e2741179b54fbd72cea89b09ce146e856d4711d5c6e4848"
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
