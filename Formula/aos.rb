class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.982.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.982.0/aos-darwin-arm64"
    sha256 "9ddd4741960754ac34e1572fea18c9aa71cee038d3434175f56debd6968d316c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.982.0/aoscompose-darwin-arm64"
      sha256 "9ddd4741960754ac34e1572fea18c9aa71cee038d3434175f56debd6968d316c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.982.0/aosguard-darwin-arm64"
      sha256 "55d47a7d803d9a6c54c78deceeb7214fe719b3369d1ffb2a44bbf1a26ba347d5"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.982.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "2ccf3bb4cb9187bd2a5d2eb731995f969e82cb1fc678e385cfcf5194599bc8b4"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.982.0/aos-linux-amd64"
      sha256 "2bdf10d85b1afb9ce60742a17efaf9a828dbbb6bc8958e09b7acaf0b6b5576c1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.982.0/aoscompose-linux-amd64"
        sha256 "2bdf10d85b1afb9ce60742a17efaf9a828dbbb6bc8958e09b7acaf0b6b5576c1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.982.0/aosguard-linux-amd64"
        sha256 "7613485d74eab7033d5ef4c06730a9a0388d9458aec99145985b26f08d025dd7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.982.0/treehouse-linux-amd64"
        sha256 "44e0e63d2b7100c1078c7faeecad1911e271ba6c13e22c20555b894f241f4140"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.982.0/aos-linux-arm64"
      sha256 "04d85f3a4d73a01565ef1e824dcf4817948ea467b54297629075dd7b3a13e6d3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.982.0/aoscompose-linux-arm64"
        sha256 "04d85f3a4d73a01565ef1e824dcf4817948ea467b54297629075dd7b3a13e6d3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.982.0/aosguard-linux-arm64"
        sha256 "c31a5c89fa4f0b2fb295ecdad2f5c33a082a6ad5e181d1d324b89d41f7e51c50"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.982.0/treehouse-linux-arm64"
        sha256 "4a8c4e985323c5d13a5e7f2e20f9a821c411417c4702f4d3f46c6f7dc222e477"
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
