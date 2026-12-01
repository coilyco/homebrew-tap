class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.742.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.742.0/aos-darwin-arm64"
    sha256 "3b39b05a359d04f4b3b44470a299ff2a78bab180be141c443f1a01d864d00162"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.742.0/aoscompose-darwin-arm64"
      sha256 "3b39b05a359d04f4b3b44470a299ff2a78bab180be141c443f1a01d864d00162"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.742.0/aosguard-darwin-arm64"
      sha256 "99035ead1197dda04db5cb260942109b12ec929b8a6e3719c9b44395d060e12a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.742.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "fa406ea4f7aa3457278e93157e0e50248340302099be9fb751be8a4f5df14f98"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.742.0/aos-linux-amd64"
      sha256 "67fe17d645551708663662d26788d7cc3a260fbfc234eb17dd5ca799e0149e3b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.742.0/aoscompose-linux-amd64"
        sha256 "67fe17d645551708663662d26788d7cc3a260fbfc234eb17dd5ca799e0149e3b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.742.0/aosguard-linux-amd64"
        sha256 "70181ee8ef6f98c10cf67d640a0e76fd9c79e2d005fc07c83d8465d0832d9591"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.742.0/treehouse-linux-amd64"
        sha256 "e8e75d0bd5946e9b7cc89aad1a60f8c0fe0bd98da44912e196cd5edd23d2a8e2"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.742.0/aos-linux-arm64"
      sha256 "0dac821e3a198df2924e75fbef532ddf4e989f12ce7331eaa2e792c7184f08af"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.742.0/aoscompose-linux-arm64"
        sha256 "0dac821e3a198df2924e75fbef532ddf4e989f12ce7331eaa2e792c7184f08af"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.742.0/aosguard-linux-arm64"
        sha256 "e0dc8e287e57a430f838461059dc25031f9f4f98cd73fdd3f10f05a919ff5ded"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.742.0/treehouse-linux-arm64"
        sha256 "7e523dac0ec5a2d8c7e1df5a18a7096a3f5e68490da4da04cb163603cb79b82e"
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
