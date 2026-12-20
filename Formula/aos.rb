class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1043.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1043.0/aos-darwin-arm64"
    sha256 "71367ea5f1b70dd7a3ed1985846109f748292d0146f09d66f8b2af0da3d7b8b7"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1043.0/aoscompose-darwin-arm64"
      sha256 "71367ea5f1b70dd7a3ed1985846109f748292d0146f09d66f8b2af0da3d7b8b7"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1043.0/aosguard-darwin-arm64"
      sha256 "7fc02b974f1eb72a17aea67b467dfc001d7dc4d95dc57d973593da3a29214a72"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1043.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d3ad4f7d7d42d3b4a6778409cc3b39057504425b1254ae01210127cbe914bcff"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1043.0/aos-linux-amd64"
      sha256 "ee33cb45c82b69ba397052b8dec256f0092f9aa47f4708cd69ecaad023469849"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1043.0/aoscompose-linux-amd64"
        sha256 "ee33cb45c82b69ba397052b8dec256f0092f9aa47f4708cd69ecaad023469849"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1043.0/aosguard-linux-amd64"
        sha256 "d100740eca848510bf2dc87a7cf8609105de74a9013220fab751ee9fa8df5363"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1043.0/treehouse-linux-amd64"
        sha256 "f2f4e1096cbdfccf8085e2253a554513d44546addeb9f6613026a8607ab0891c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1043.0/aos-linux-arm64"
      sha256 "60e81901e05b3c0a1f4b0f808b327835393360f17c649f79f0a3b6c68531fc8f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1043.0/aoscompose-linux-arm64"
        sha256 "60e81901e05b3c0a1f4b0f808b327835393360f17c649f79f0a3b6c68531fc8f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1043.0/aosguard-linux-arm64"
        sha256 "fcee3e49b1e91a0f962fe65b338b3a19c8e97495e0628de6e1df39d628b578c2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1043.0/treehouse-linux-arm64"
        sha256 "7eb58a2ea71d27d4a798c673ba8dacdd2ed5b85bbcc90e5460839a9e270b4763"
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
