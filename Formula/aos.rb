class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1133.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1133.0/aos-darwin-arm64"
    sha256 "c7292ccb7ee8ff4908d45391bad06ecb7ef1d82636fc2440df1ab0ff748c3568"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1133.0/aoscompose-darwin-arm64"
      sha256 "c7292ccb7ee8ff4908d45391bad06ecb7ef1d82636fc2440df1ab0ff748c3568"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1133.0/aosguard-darwin-arm64"
      sha256 "8d4e241480e1f4ac863cdcf18b37b4c4ff5a6c88e15d1cf3617fd07619f4c674"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1133.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e29fe1e7e0f6e887761b386f779dce90bba31e26b4716d5b7836f21d94010ddd"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1133.0/aos-linux-amd64"
      sha256 "7a9b0122ec224c9dfc2d889790ed31e571a1f28c848e8664a268189cbdfd852c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1133.0/aoscompose-linux-amd64"
        sha256 "7a9b0122ec224c9dfc2d889790ed31e571a1f28c848e8664a268189cbdfd852c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1133.0/aosguard-linux-amd64"
        sha256 "6c9fb4c01d9bef331ded98e81d8bb5f0a95e2e8f6285de4ec21b2ecbc9b0b8dd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1133.0/treehouse-linux-amd64"
        sha256 "1ac3a493f4fe4c229da1fb369a892afe9e6bd6a14f51efc0e6f1edf783ef80d2"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1133.0/aos-linux-arm64"
      sha256 "dfa65fd9ab52b12301d22bf9e242364421f20c104f6ee4c0beab25c60a8444d5"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1133.0/aoscompose-linux-arm64"
        sha256 "dfa65fd9ab52b12301d22bf9e242364421f20c104f6ee4c0beab25c60a8444d5"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1133.0/aosguard-linux-arm64"
        sha256 "e6b1e4f551512e025063a720a6a2625219fe572261bf8eb8118b8c1d105a9b8d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1133.0/treehouse-linux-arm64"
        sha256 "c8945d705437f136b712e930a61c2abe763843bbc2f9ae88645f9a80f0798e34"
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
