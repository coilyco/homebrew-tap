class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.979.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.979.0/aos-darwin-arm64"
    sha256 "cf8d44bc983ff7008eb06a04c42fd97cfb9ebd5ce29ec8378ed0b6448f7829b4"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.979.0/aoscompose-darwin-arm64"
      sha256 "cf8d44bc983ff7008eb06a04c42fd97cfb9ebd5ce29ec8378ed0b6448f7829b4"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.979.0/aosguard-darwin-arm64"
      sha256 "83d8d9064a5db95c1d25480465e97fa3a2570fe145789c78c0743f25536fcbc0"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.979.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "99880f8523fc4552c8584ed8d732a3888920632bb75704b5aa0995bac3906069"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.979.0/aos-linux-amd64"
      sha256 "7daefc463930f8da6a070db58f29867ec71abbbfcb550c2b330d11f175bd289c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.979.0/aoscompose-linux-amd64"
        sha256 "7daefc463930f8da6a070db58f29867ec71abbbfcb550c2b330d11f175bd289c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.979.0/aosguard-linux-amd64"
        sha256 "f6788d8631227c507b2743bb64ee2f47c82ab1c18871ae155c1c959185814976"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.979.0/treehouse-linux-amd64"
        sha256 "a3257ce0f8c7c31dfeace10b89c9acfd3ad38193a0cb479f38561a910f9f1277"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.979.0/aos-linux-arm64"
      sha256 "e6ff1aad7a421bbb3c5ffb0c3273897e18b48a61f28de3d975afff7701e66ffc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.979.0/aoscompose-linux-arm64"
        sha256 "e6ff1aad7a421bbb3c5ffb0c3273897e18b48a61f28de3d975afff7701e66ffc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.979.0/aosguard-linux-arm64"
        sha256 "ed27e98d060295be59cfcae711b9b189e6048c48099a51871ee4ad3efd48bef4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.979.0/treehouse-linux-arm64"
        sha256 "36778780e6e9da78915441d3c180e18481628f5680a8dbec57715c2dd6fa8b76"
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
