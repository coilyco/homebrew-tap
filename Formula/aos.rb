class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1105.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1105.0/aos-darwin-arm64"
    sha256 "63a8276e509986ea4fe59b3e94512011111be5e01bda4bf6659fd41dfe5985af"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1105.0/aoscompose-darwin-arm64"
      sha256 "63a8276e509986ea4fe59b3e94512011111be5e01bda4bf6659fd41dfe5985af"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1105.0/aosguard-darwin-arm64"
      sha256 "1352976cc4530fc587f342ee2433feaec3e7034880314193b0cfab4770157d4f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1105.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "7870ade84b333b8f1803595f14cb44fda958ecea9867d1b97dcae32798060cb7"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1105.0/aos-linux-amd64"
      sha256 "ae79b01c94fc1a296c2d701a9ecdc0e815a6310f1a9e22a72617c9e02b67452a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1105.0/aoscompose-linux-amd64"
        sha256 "ae79b01c94fc1a296c2d701a9ecdc0e815a6310f1a9e22a72617c9e02b67452a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1105.0/aosguard-linux-amd64"
        sha256 "a0ad51b33a2f3c4a576c56357f80f0ab43ed1761e03dc66cd9584ebfb6fba8b3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1105.0/treehouse-linux-amd64"
        sha256 "a8925c259bb4959a664015c6a27949e668f5ac9be65cfff7543d1b1aca6897c5"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1105.0/aos-linux-arm64"
      sha256 "a11a65395d7fd2fdde656b8ae9d8726ff5372c9dae67a8ad1b07a6622d709da6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1105.0/aoscompose-linux-arm64"
        sha256 "a11a65395d7fd2fdde656b8ae9d8726ff5372c9dae67a8ad1b07a6622d709da6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1105.0/aosguard-linux-arm64"
        sha256 "07d8948a9ce16e3c9eb0b910ecddab3c2451ac5970d12fed005e96d12d351182"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1105.0/treehouse-linux-arm64"
        sha256 "0d73966450154017beaccb1a88cffd93173883b142f9ac21415295cf1f010cb1"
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
