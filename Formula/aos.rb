class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1147.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1147.0/aos-darwin-arm64"
    sha256 "4d9259ac68cb6272d414b803083ab111cc494fc661020a3db5c3293add55fc0f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1147.0/aoscompose-darwin-arm64"
      sha256 "4d9259ac68cb6272d414b803083ab111cc494fc661020a3db5c3293add55fc0f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1147.0/aosguard-darwin-arm64"
      sha256 "23989c9863ddba70d0bf07bb6cca9c384fabb26349fd065f3d7d7fd2372b01e2"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1147.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "474696d97e58f7276425dffa2c1f03571f38b8f75f395f5155afbc7f6cd1348f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1147.0/aos-linux-amd64"
      sha256 "a03c326e689430160a39418235c3eaf5903b4c00235183012dc68052aaa2485d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1147.0/aoscompose-linux-amd64"
        sha256 "a03c326e689430160a39418235c3eaf5903b4c00235183012dc68052aaa2485d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1147.0/aosguard-linux-amd64"
        sha256 "4ab91cb8da2bc304519d1c804529838fd50ef6d077ec97345ca8e47683e5cbc1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1147.0/treehouse-linux-amd64"
        sha256 "e86158f1529fc48a8b725d6398ab66bd32e879de37141e2e3fb6de391f570281"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1147.0/aos-linux-arm64"
      sha256 "e5ea243ae089ec79062468cbcadd5afdb77a30033bb19f43514a2a5fba853d4e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1147.0/aoscompose-linux-arm64"
        sha256 "e5ea243ae089ec79062468cbcadd5afdb77a30033bb19f43514a2a5fba853d4e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1147.0/aosguard-linux-arm64"
        sha256 "c5d389d1df99366a77b8d97b5c9f3a4b64e2fe0ed37bed10c4153b3e7b1d2d29"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1147.0/treehouse-linux-arm64"
        sha256 "15636ffb71ec81e458e735f5c26f1f9002dabeb9ee014125664efee8ba900370"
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
