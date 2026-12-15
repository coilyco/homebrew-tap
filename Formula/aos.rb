class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.966.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.966.0/aos-darwin-arm64"
    sha256 "f5cdf55cd240b26e60012aa1c3ee8b047dcb88e45370cd73a70f7497ba5a1062"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.966.0/aoscompose-darwin-arm64"
      sha256 "f5cdf55cd240b26e60012aa1c3ee8b047dcb88e45370cd73a70f7497ba5a1062"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.966.0/aosguard-darwin-arm64"
      sha256 "6b076d1930072efe0ed4e7e813c08d3aaef50788583fa750a33f3afc0a95cd58"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.966.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "be25dac6a681a83733c7f57e4154ebe2780556d5fa9767a795a112114c43eee8"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.966.0/aos-linux-amd64"
      sha256 "1bc378553db67e26c6c1b371c46d59d118d9f89bbbdc1ab68488b93426bd4527"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.966.0/aoscompose-linux-amd64"
        sha256 "1bc378553db67e26c6c1b371c46d59d118d9f89bbbdc1ab68488b93426bd4527"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.966.0/aosguard-linux-amd64"
        sha256 "8574b0a633faee148c3aa97cf66753000bf793bee62e567638508978e7c29912"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.966.0/treehouse-linux-amd64"
        sha256 "c1b1d2fc58668d73d366d0cff933708918bedecf5123ca04b28879825d590eba"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.966.0/aos-linux-arm64"
      sha256 "988362caf71692332cf8975c36307b6e186fb52d4d5b5e95adfb44705e2a22ec"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.966.0/aoscompose-linux-arm64"
        sha256 "988362caf71692332cf8975c36307b6e186fb52d4d5b5e95adfb44705e2a22ec"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.966.0/aosguard-linux-arm64"
        sha256 "8c60361aa23f484e31b52bc73f4866758cf42faf4039d88bda32e62531a3aa7f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.966.0/treehouse-linux-arm64"
        sha256 "f9f24b95e3dfc9692f484559992b938a10d30cbfad6bc945067f73f36273f481"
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
