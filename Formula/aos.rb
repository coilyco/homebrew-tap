class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.710.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.710.0/aos-darwin-arm64"
    sha256 "057d77c7f4974853c4d251a52aee0404a5b162f492eb434eae681370b36dca58"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.710.0/aoscompose-darwin-arm64"
      sha256 "057d77c7f4974853c4d251a52aee0404a5b162f492eb434eae681370b36dca58"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.710.0/aosguard-darwin-arm64"
      sha256 "0acd6addec6841680fcea7eb729d99437c2b48711447847028ac879c5a730308"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.710.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "96ec951b947044f34814170c0a36243e06168420525b53dccff23af72f5f818f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.710.0/aos-linux-amd64"
      sha256 "7c50ba05335842736362f04ca8a46f65a095575107bbbdd3b9fece7c1e524d83"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.710.0/aoscompose-linux-amd64"
        sha256 "7c50ba05335842736362f04ca8a46f65a095575107bbbdd3b9fece7c1e524d83"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.710.0/aosguard-linux-amd64"
        sha256 "ae489f6c1f15f526980b5145011c0d87b71a2e7fd7c3274d81fc9bc7b89a0a87"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.710.0/treehouse-linux-amd64"
        sha256 "e4cbf26c73cd4b1c0ea9a2e0c9d05d0ba1aa2ade4d48e8c72208e90c057f56a0"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.710.0/aos-linux-arm64"
      sha256 "0a640d1bf99d1ff02f839187357bf0e1950075444a0e6baf8fbd0deb357cd2be"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.710.0/aoscompose-linux-arm64"
        sha256 "0a640d1bf99d1ff02f839187357bf0e1950075444a0e6baf8fbd0deb357cd2be"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.710.0/aosguard-linux-arm64"
        sha256 "b5782cdd955c1e6c1f946300542c2653fe172cbaa02b14c2cad44e9ad3723a32"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.710.0/treehouse-linux-arm64"
        sha256 "8885fbb8b82431120a6a0047fd899a5c8f828f632dc24a17669c2e524906c216"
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
