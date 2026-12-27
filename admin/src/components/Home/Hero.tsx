import React from 'react';
import "./Hero.css";

export default function Hero() {
  return (
    <section className="hero">

      <div className="hero-content">

        <span className="hero-tag">
          Your Career Starts Here
        </span>

        <h1>
          Learn Skills.
          <br />
          Gain Experience.
          <br />
          <span>Build Your Career.</span>
        </h1>

        <p>
          Learn industry-ready skills through practical
          training, live projects, expert mentorship
          and real-world experience.
        </p>

        <div className="hero-buttons">
          <a href="#programs" className="primary-btn">
            Explore Programs
          </a>

          <a href="#about" className="secondary-btn">
            Learn More
          </a>
        </div>

      </div>

      <div className="hero-visual">
        <div className="visual-card">
          <span>WeIntern Learning</span>
          <h2>Learn. Build. Grow.</h2>
          <p>Turn your skills into opportunities.</p>
        </div>
      </div>

    </section>
  );
}